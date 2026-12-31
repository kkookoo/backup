#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <immintrin.h>
#include <limits>
#include <memory>
#include <system_error>
#include <thread>
#include <vector>

#if defined(_MSC_VER)
#include <intrin.h>
#define FC_INLINE __forceinline
#else
#define FC_INLINE inline __attribute__((always_inline))
#endif

namespace {

constexpr std::size_t sparse_width = 96;
constexpr std::size_t sparse_k_block = 96;

struct AlignedFree {
    void operator()(float* pointer) const noexcept { _mm_free(pointer); }
};
using AlignedFloats = std::unique_ptr<float, AlignedFree>;

AlignedFloats aligned_floats(std::size_t count) {
    auto* pointer = static_cast<float*>(_mm_malloc(count * sizeof(float), 64));
    if (!pointer) {
        throw std::bad_alloc();
    }
    return AlignedFloats(pointer);
}

std::size_t ceil_div(std::size_t value, std::size_t divisor) {
    return value / divisor + (value % divisor != 0);
}

template <typename Function>
void parallel_jobs(std::size_t jobs, std::size_t workers, const Function& function) {
    workers = std::min(workers, jobs);
    if (workers <= 1) {
        for (std::size_t job = 0; job < jobs; ++job) {
            function(0, job);
        }
        return;
    }

    std::atomic<std::size_t> next{0};
    const auto run = [&](std::size_t worker) {
        for (;;) {
            const std::size_t job = next.fetch_add(1, std::memory_order_relaxed);
            if (job >= jobs) {
                return;
            }
            function(worker, job);
        }
    };

    std::vector<std::thread> team;
    team.reserve(workers - 1);
    for (std::size_t worker = 1; worker < workers; ++worker) {
        try {
            team.emplace_back(run, worker);
        } catch (const std::system_error&) {
            break;
        }
    }
    run(0);
    for (auto& thread : team) {
        thread.join();
    }
}

bool mostly_zero(const float* input, std::size_t rows, std::size_t columns) {
    const std::size_t samples = std::min<std::size_t>(rows, 32);
    std::size_t zeros = 0;
    for (std::size_t i = 0; i < samples; ++i) {
        const float* row = input + (i * rows / samples) * columns;
        for (std::size_t k = 0; k < columns; ++k) {
            zeros += (row[k] == 0.0f);
        }
    }
    return zeros > samples * columns * 5 / 8;
}

bool all_finite(const float* matrix, std::size_t count) {
    const __m256 sign = _mm256_set1_ps(-0.0f);
    const __m256 finite_max = _mm256_set1_ps(std::numeric_limits<float>::max());
    std::size_t i = 0;
    for (; i + 8 <= count; i += 8) {
        const __m256 absolute = _mm256_andnot_ps(sign, _mm256_loadu_ps(matrix + i));
        if (_mm256_movemask_ps(_mm256_cmp_ps(absolute, finite_max, _CMP_LE_OQ)) != 255) {
            return false;
        }
    }
    for (; i < count; ++i) {
        if (!std::isfinite(matrix[i])) {
            return false;
        }
    }
    return true;
}

static_assert(sparse_k_block <= 256, "K position must fit in one byte");

struct SparsePermutations {
    alignas(32) int lanes[256][8]{};
    std::uint64_t positions[256]{};
    unsigned char counts[256]{};

    SparsePermutations() {
        for (unsigned mask = 1; mask < 256; ++mask) {
            for (unsigned lane = 0; lane < 8; ++lane) {
                if (mask & (1u << lane)) {
                    const unsigned slot = counts[mask]++;
                    lanes[mask][slot] = static_cast<int>(lane);
                    positions[mask] |= std::uint64_t{lane} << (8 * slot);
                }
            }
        }
    }
};

void pack_sparse_rows(const float* input, std::size_t rows, std::size_t depth, std::size_t block, std::uint8_t* indices, float* packed, std::size_t* offsets) {
    static const SparsePermutations permutations;
    const std::size_t start = block * sparse_k_block;
    const std::size_t length = std::min(depth - start, sparse_k_block);
    const __m256 zero = _mm256_setzero_ps();
    std::size_t used = 0;
    for (std::size_t row = 0; row < rows; ++row) {
        offsets[row] = used;
        const float* values = input + row * depth + start;
        std::size_t k = 0;
        for (; k + 8 <= length; k += 8) {
            const __m256 vector = _mm256_loadu_ps(values + k);
            const unsigned mask = static_cast<unsigned>(_mm256_movemask_ps(_mm256_cmp_ps(vector, zero, _CMP_NEQ_UQ)));
            const auto selector = _mm256_load_si256(reinterpret_cast<const __m256i*>(permutations.lanes[mask]));
            _mm256_storeu_ps(packed + used, _mm256_permutevar8x32_ps(vector, selector));
            const std::uint64_t positions = permutations.positions[mask] + k * UINT64_C(0x0101010101010101);
            std::memcpy(indices + used, &positions, sizeof(positions));
            used += permutations.counts[mask];
        }
        for (; k < length; ++k) {
            if (values[k] != 0.0f) {
                indices[used] = static_cast<std::uint8_t>(k);
                packed[used++] = values[k];
            }
        }
    }
    offsets[rows] = used;
}

template <bool Stream>
FC_INLINE void store_output(float* destination, __m256 value) {
    if (Stream) {
        _mm256_stream_ps(destination, value);
    } else {
        _mm256_storeu_ps(destination, value);
    }
}

template <bool First, bool Last, bool Stream = false>
FC_INLINE void sparse_row(const std::uint8_t* indices, const std::uint8_t* end, const float* values, const float* weights, float* accumulator, const float* bias, float* output) {
    const __m256 zero = _mm256_setzero_ps();
    __m256 s0 = First ? zero : _mm256_load_ps(accumulator +  0);
    __m256 s1 = First ? zero : _mm256_load_ps(accumulator +  8);
    __m256 s2 = First ? zero : _mm256_load_ps(accumulator + 16);
    __m256 s3 = First ? zero : _mm256_load_ps(accumulator + 24);
    __m256 s4 = First ? zero : _mm256_load_ps(accumulator + 32);
    __m256 s5 = First ? zero : _mm256_load_ps(accumulator + 40);
    __m256 s6 = First ? zero : _mm256_load_ps(accumulator + 48);
    __m256 s7 = First ? zero : _mm256_load_ps(accumulator + 56);
    __m256 s8 = First ? zero : _mm256_load_ps(accumulator + 64);
    __m256 s9 = First ? zero : _mm256_load_ps(accumulator + 72);
    __m256 s10 = First ? zero : _mm256_load_ps(accumulator + 80);
    __m256 s11 = First ? zero : _mm256_load_ps(accumulator + 88);

    for (; indices != end; ++indices, ++values) {
        const float* w = weights + std::size_t{*indices} * sparse_width;
        const __m256 x = _mm256_broadcast_ss(values);
        s0 = _mm256_fmadd_ps(x, _mm256_load_ps(w), s0);
        s1 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 8), s1);
        s2 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 16), s2);
        s3 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 24), s3);
        s4 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 32), s4);
        s5 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 40), s5);
        s6 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 48), s6);
        s7 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 56), s7);
        s8 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 64), s8);
        s9 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 72), s9);
        s10 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 80), s10);
        s11 = _mm256_fmadd_ps(x, _mm256_load_ps(w + 88), s11);
    }

#define FC_STORE(offset, sum)                                                     \
    if (Last) {                                                                  \
        store_output<Stream>(output + offset,                                    \
            _mm256_max_ps(zero, _mm256_add_ps(sum, _mm256_loadu_ps(bias + offset)))); \
    } else {                                                                     \
        _mm256_store_ps(accumulator + offset, sum);                               \
    }
    FC_STORE(0, s0);
    FC_STORE(8, s1);
    FC_STORE(16, s2);
    FC_STORE(24, s3);
    FC_STORE(32, s4);
    FC_STORE(40, s5);
    FC_STORE(48, s6);
    FC_STORE(56, s7);
    FC_STORE(64, s8);
    FC_STORE(72, s9);
    FC_STORE(80, s10);
    FC_STORE(88, s11);
#undef FC_STORE
}

template <bool First, bool Last, bool Stream = false>
void sparse_panel(std::size_t rows, std::size_t columns, const std::uint8_t* indices, const float* values, const std::size_t* offsets, const float* weights, float* accumulator, const float* bias, float* output) {
    for (std::size_t row = 0; row < rows; ++row) {
        const std::size_t start = offsets[row];
        sparse_row<First, Last, Stream>(indices + start, indices + offsets[row + 1], values + start, weights, accumulator + row * sparse_width, bias, output + row * columns);
    }
}

bool sparse_layer(std::size_t rows, std::size_t depth, std::size_t columns, const float* matrix, const float* bias, const float* input, float* output, std::size_t workers) {
    constexpr std::size_t row_tile = 512;
    const std::size_t k_blocks = ceil_div(depth, sparse_k_block);
    const std::size_t bands = ceil_div(columns, sparse_width);
    const std::size_t row_tiles = ceil_div(rows, row_tile);
    workers = std::min(workers, bands * row_tiles);
    const bool pack_per_worker = (row_tiles == 1);
    const std::size_t weight_panels = pack_per_worker ? workers : bands;
    std::unique_ptr<std::uint8_t[]> indices(new std::uint8_t[rows * depth]);
    auto values = aligned_floats(rows * depth);
    std::unique_ptr<std::size_t[]> offsets(new std::size_t[k_blocks * (rows + 1)]);
    auto packed_weights = aligned_floats(weight_panels * depth * sparse_width);
    const std::size_t scratch_stride = std::min(rows, row_tile) * sparse_width;
    auto accumulators = aligned_floats(workers * scratch_stride);

    const auto pack_band = [&](std::size_t band, float* destination) {
        const std::size_t column = band * sparse_width;
        if (columns - column >= sparse_width) {
            for (std::size_t k = 0; k < depth; ++k) {
                std::memcpy(destination + k * sparse_width, matrix + k * columns + column, sparse_width * sizeof(float));
            }
        } else {
            const std::size_t width = columns - column;
            for (std::size_t k = 0; k < depth; ++k) {
                float* packed_row = destination + k * sparse_width;
                std::memcpy(packed_row, matrix + k * columns + column, width * sizeof(float));
                std::fill(packed_row + width, packed_row + sparse_width, 0.0f);
            }
        }
    };

    constexpr std::size_t bands_per_job = 4;
    constexpr std::size_t k_per_job = 512;
    const std::size_t band_groups = ceil_div(bands, bands_per_job);
    const std::size_t weight_jobs = band_groups * ceil_div(depth, k_per_job);
    std::atomic<bool> finite_weights{true};
    const std::size_t pack_jobs = k_blocks + (pack_per_worker ? 0 : weight_jobs);

    parallel_jobs(pack_jobs, workers, [&](std::size_t, std::size_t job) {
        if (job < k_blocks) {
            const std::size_t k = job * sparse_k_block;
            const std::size_t length = std::min(depth - k, sparse_k_block);
            if (pack_per_worker && !all_finite(matrix + k * columns, length * columns)) {
                finite_weights.store(false, std::memory_order_relaxed);
            }
            pack_sparse_rows(input, rows, depth, job, indices.get() + k * rows, values.get() + k * rows, offsets.get() + job * (rows + 1));
            return;
        }

        const std::size_t rectangle = job - k_blocks;
        const std::size_t first_band = rectangle % band_groups * bands_per_job;
        const std::size_t end_band = std::min(first_band + bands_per_job, bands);
        const std::size_t first_k = rectangle / band_groups * k_per_job;
        const std::size_t end_k = std::min(first_k + k_per_job, depth);
        const auto exponent = _mm256_set1_epi32(0x7f800000);
        auto nonfinite = _mm256_setzero_si256();
        auto valid_tail = true;
        for (std::size_t k = first_k; k < end_k; ++k) {
            const float* source_row = matrix + k * columns;
            for (std::size_t band = first_band; band < end_band; ++band) {
                const std::size_t column = band * sparse_width;
                const auto* source = source_row + column;
                auto* destination = packed_weights.get() + (band * depth + k) * sparse_width;
                if (columns - column >= sparse_width) {
                    for (std::size_t i = 0; i < sparse_width; i += 8) {
                        const auto vector = _mm256_loadu_ps(source + i);
                        _mm256_store_ps(destination + i, vector);
                        const auto bits = _mm256_castps_si256(vector);
                        const auto exponent_bits = _mm256_and_si256(bits, exponent);
                        nonfinite = _mm256_or_si256(nonfinite, _mm256_cmpeq_epi32(exponent_bits, exponent));
                    }
                } else {
                    const std::size_t width = columns - column;
                    std::memcpy(destination, source, width * sizeof(float));
                    std::fill(destination + width, destination + sparse_width, 0.0f);
                    if (!all_finite(source, width)) {
                        valid_tail = false;
                    }
                }
            }
        }
        if (!valid_tail || !_mm256_testz_si256(nonfinite, nonfinite)) {
            finite_weights.store(false, std::memory_order_relaxed);
        }
    });

    if (!finite_weights.load(std::memory_order_relaxed)) {
        return false;
    }

    parallel_jobs(bands * row_tiles, workers, [&](std::size_t worker, std::size_t job) {
        const std::size_t band = job / row_tiles;
        const std::size_t first_row = (job % row_tiles) * row_tile;
        const std::size_t height = std::min(rows - first_row, row_tile);
        const std::size_t column = band * sparse_width;
        const std::size_t width = std::min(columns - column, sparse_width);
        const std::size_t panel = pack_per_worker ? worker : band;
        float* weights = packed_weights.get() + panel * depth * sparse_width;
        if (pack_per_worker) {
            pack_band(band, weights);
        }
        float* sums = accumulators.get() + worker * scratch_stride;
        float* destination = output + first_row * columns + column;

        const bool stream = rows >= row_tile && columns % 16 == 0 &&
            reinterpret_cast<std::uintptr_t>(destination) % 64 == 0;
        for (std::size_t block = 0; block < k_blocks; ++block) {
            const std::size_t k = block * sparse_k_block;
            const std::uint8_t* block_indices = indices.get() + k * rows;
            const float* block_values = values.get() + k * rows;
            const std::size_t* block_offsets = offsets.get() + block * (rows + 1) + first_row;
            const float* block_weights = weights + k * sparse_width;
            const bool finalize = (block + 1 == k_blocks && width == sparse_width);
            if (block == 0 && finalize) {
                sparse_panel<true, true>(height, columns, block_indices, block_values, block_offsets, block_weights, sums, bias + column, destination);
            } else if (block == 0) {
                sparse_panel<true, false>(height, columns, block_indices, block_values, block_offsets, block_weights, sums, bias + column, destination);
            } else if (finalize && stream) {
                sparse_panel<false, true, true>(height, columns, block_indices, block_values, block_offsets, block_weights, sums, bias + column, destination);
                _mm_sfence();
            } else if (finalize) {
                sparse_panel<false, true>(height, columns, block_indices, block_values, block_offsets, block_weights, sums, bias + column, destination);
            } else {
                sparse_panel<false, false>(height, columns, block_indices, block_values, block_offsets, block_weights, sums, bias + column, destination);
            }
        }

        if (width < sparse_width) {
            const __m256 zero = _mm256_setzero_ps();
            for (std::size_t row = 0; row < height; ++row) {
                const float* partial = sums + row * sparse_width;
                float* target = destination + row * columns;
                std::size_t j = 0;
                for (; j + 8 <= width; j += 8) {
                    const __m256 value = _mm256_add_ps(_mm256_load_ps(partial + j), _mm256_loadu_ps(bias + column + j));
                    _mm256_storeu_ps(target + j, _mm256_max_ps(zero, value));
                }
                for (; j < width; ++j) {
                    const float value = partial[j] + bias[column + j];
                    target[j] = value < 0.0f ? 0.0f : value;
                }
            }
        }
    });
    return true;
}

void dense_layer(std::size_t rows, std::size_t depth, std::size_t columns, const float* matrix, const float* bias, const float* input, float* output, std::size_t workers) {
    constexpr std::size_t width = 32;
    constexpr std::size_t row_block = 8;
    const std::size_t bands = ceil_div(columns, width);
    parallel_jobs(ceil_div(rows, row_block) * bands, workers, [&](std::size_t, std::size_t task) {
        const std::size_t first_row = (task / bands) * row_block;
        const std::size_t first_col = (task % bands) * width;
        const std::size_t end_row = std::min(rows, first_row + row_block);
        const std::size_t end_col = std::min(columns, first_col + width);
        const __m256 zero = _mm256_setzero_ps();
        for (std::size_t row = first_row; row < end_row; ++row) {
            const float* x = input + row * depth;
            std::size_t col = first_col;
            if (end_col - first_col == width) {
                __m256 s0 = zero, s1 = zero, s2 = zero, s3 = zero;
                for (std::size_t k = 0; k < depth; ++k) {
                    const float* w = matrix + k * columns + col;
                    const __m256 value = _mm256_broadcast_ss(x + k);
                    s0 = _mm256_fmadd_ps(value, _mm256_loadu_ps(w), s0);
                    s1 = _mm256_fmadd_ps(value, _mm256_loadu_ps(w + 8), s1);
                    s2 = _mm256_fmadd_ps(value, _mm256_loadu_ps(w + 16), s2);
                    s3 = _mm256_fmadd_ps(value, _mm256_loadu_ps(w + 24), s3);
                }
                float* y = output + row * columns + col;
                _mm256_storeu_ps(y, _mm256_max_ps(zero, _mm256_add_ps(s0, _mm256_loadu_ps(bias + col))));
                _mm256_storeu_ps(y + 8, _mm256_max_ps(zero, _mm256_add_ps(s1, _mm256_loadu_ps(bias + col + 8))));
                _mm256_storeu_ps(y + 16, _mm256_max_ps(zero, _mm256_add_ps(s2, _mm256_loadu_ps(bias + col + 16))));
                _mm256_storeu_ps(y + 24, _mm256_max_ps(zero, _mm256_add_ps(s3, _mm256_loadu_ps(bias + col + 24))));
                col += width;
            }
            for (; col < end_col; ++col) {
                float sum = 0.0f;
                for (std::size_t k = 0; k < depth; ++k) {
                    sum = std::fma(x[k], matrix[k * columns + col], sum);
                }
                const float value = sum + bias[col];
                output[row * columns + col] = value < 0.0f ? 0.0f : value;
            }
        }
    });
}

}

void fc_layer(std::size_t data_cnt, std::size_t input_dim, std::size_t output_dim, float* matrix, float* bias, float* input, float* output, int threads) {
    if (data_cnt == 0 || output_dim == 0) {
        return;
    }
    const auto workers = static_cast<std::size_t>(std::max(threads, 1));
    if (input_dim == 0) {
        parallel_jobs(data_cnt, workers, [&](std::size_t, std::size_t row) {
            for (std::size_t col = 0; col < output_dim; ++col) {
                const float value = 0.0f + bias[col];
                output[row * output_dim + col] = value < 0.0f ? 0.0f : value;
            }
        });
        return;
    }
    if (input_dim >= 32 && output_dim >= 32 && mostly_zero(input, data_cnt, input_dim) && sparse_layer(data_cnt, input_dim, output_dim, matrix, bias, input, output, workers)) {
        return;
    }
    dense_layer(data_cnt, input_dim, output_dim, matrix, bias, input, output, workers);
}

#undef FC_INLINE