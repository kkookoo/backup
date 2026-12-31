#include <cuda_runtime.h>

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define MOD 998244353u
#define ROOT 3u
#define MAX_NTT_LOG 23

#define CHECK_CUDA(call)                                                     \
    do {                                                                     \
        cudaError_t err = call;                                              \
        if (err != cudaSuccess) {                                            \
            printf("CUDA error: %s at line %d\n", cudaGetErrorString(err),  \
                   __LINE__);                                                \
            exit(1);                                                         \
        }                                                                    \
    } while (0)

__host__ __device__ static unsigned int mod_pow(unsigned int base,
                                                unsigned int exp) {
    unsigned long long result = 1;
    unsigned long long x = base;

    while (exp > 0) {
        if (exp & 1u) {
            result = (result * x) % MOD;
        }
        x = (x * x) % MOD;
        exp >>= 1u;
    }

    return (unsigned int)result;
}

__host__ static unsigned int mod_inv(unsigned int x) {
    return mod_pow(x, MOD - 2);
}

__device__ static unsigned int bit_reverse(unsigned int x, int log_n) {
    unsigned int y = 0;

    for (int i = 0; i < log_n; i++) {
        y = (y << 1u) | (x & 1u);
        x >>= 1u;
    }

    return y;
}

__global__ void bit_reverse_kernel(unsigned int* a, int n, int log_n) {
    unsigned int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i >= (unsigned int)n) {
        return;
    }

    unsigned int j = bit_reverse(i, log_n);

    if (i < j) {
        unsigned int tmp = a[i];
        a[i] = a[j];
        a[j] = tmp;
    }
}

__global__ void ntt_stage_kernel(unsigned int* a, int n, int len,
                                 unsigned int wlen) {
    unsigned int t = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned int total = (unsigned int)n / 2u;

    if (t >= total) {
        return;
    }

    unsigned int half = (unsigned int)len / 2u;
    unsigned int group = t / half;
    unsigned int j = t - group * half;
    unsigned int base = group * (unsigned int)len;

    unsigned int w = mod_pow(wlen, j);
    unsigned int u = a[base + j];
    unsigned int v =
        (unsigned int)(((unsigned long long)a[base + j + half] * w) % MOD);

    unsigned int x = u + v;
    if (x >= MOD) {
        x -= MOD;
    }

    unsigned int y = (u >= v) ? (u - v) : (u + MOD - v);

    a[base + j] = x;
    a[base + j + half] = y;
}

__global__ void pointwise_mul_kernel(unsigned int* a, const unsigned int* b,
                                     int n) {
    unsigned int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < (unsigned int)n) {
        a[i] = (unsigned int)(((unsigned long long)a[i] * b[i]) % MOD);
    }
}

__global__ void scale_kernel(unsigned int* a, int n, unsigned int factor) {
    unsigned int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < (unsigned int)n) {
        a[i] = (unsigned int)(((unsigned long long)a[i] * factor) % MOD);
    }
}

static int is_power_of_two(int n) {
    return n > 0 && (n & (n - 1)) == 0;
}

static int log2_int(int n) {
    int log_n = 0;

    while ((1 << log_n) < n) {
        log_n++;
    }

    return log_n;
}

static int next_power_of_two(int n) {
    int p = 1;

    while (p < n) {
        p <<= 1;
    }

    return p;
}

static void ntt_device_inplace(unsigned int* d_a, int n, int inverse) {
    if (!is_power_of_two(n)) {
        printf("NTT length must be a power of two\n");
        exit(1);
    }

    int log_n = log2_int(n);

    if (log_n > MAX_NTT_LOG) {
        printf("For modulus 998244353, NTT length must be <= 2^23\n");
        exit(1);
    }

    int threads = 256;
    int blocks = (n + threads - 1) / threads;

    bit_reverse_kernel<<<blocks, threads>>>(d_a, n, log_n);
    CHECK_CUDA(cudaGetLastError());

    for (int len = 2; len <= n; len <<= 1) {
        unsigned int wlen = mod_pow(ROOT, (MOD - 1) / (unsigned int)len);

        if (inverse) {
            wlen = mod_inv(wlen);
        }

        int butterfly_count = n / 2;
        blocks = (butterfly_count + threads - 1) / threads;

        ntt_stage_kernel<<<blocks, threads>>>(d_a, n, len, wlen);
        CHECK_CUDA(cudaGetLastError());
    }

    if (inverse) {
        unsigned int inv_n = mod_inv((unsigned int)n);
        blocks = (n + threads - 1) / threads;
        scale_kernel<<<blocks, threads>>>(d_a, n, inv_n);
        CHECK_CUDA(cudaGetLastError());
    }

    CHECK_CUDA(cudaDeviceSynchronize());
}

static void ntt_gpu(unsigned int* h_a, int n, int inverse) {
    unsigned int* d_a = NULL;

    CHECK_CUDA(cudaMalloc((void**)&d_a, n * sizeof(unsigned int)));
    CHECK_CUDA(cudaMemcpy(d_a, h_a, n * sizeof(unsigned int),
                          cudaMemcpyHostToDevice));

    ntt_device_inplace(d_a, n, inverse);

    CHECK_CUDA(cudaMemcpy(h_a, d_a, n * sizeof(unsigned int),
                          cudaMemcpyDeviceToHost));
    CHECK_CUDA(cudaFree(d_a));
}

static void poly_multiply_gpu(const unsigned int* a, int a_len,
                              const unsigned int* b, int b_len,
                              unsigned int* out) {
    int out_len = a_len + b_len - 1;
    int n = next_power_of_two(out_len);

    unsigned int* h_a = (unsigned int*)calloc(n, sizeof(unsigned int));
    unsigned int* h_b = (unsigned int*)calloc(n, sizeof(unsigned int));

    if (h_a == NULL || h_b == NULL) {
        printf("Host memory allocation failed\n");
        exit(1);
    }

    for (int i = 0; i < a_len; i++) {
        h_a[i] = a[i] % MOD;
    }

    for (int i = 0; i < b_len; i++) {
        h_b[i] = b[i] % MOD;
    }

    unsigned int* d_a = NULL;
    unsigned int* d_b = NULL;

    CHECK_CUDA(cudaMalloc((void**)&d_a, n * sizeof(unsigned int)));
    CHECK_CUDA(cudaMalloc((void**)&d_b, n * sizeof(unsigned int)));
    CHECK_CUDA(cudaMemcpy(d_a, h_a, n * sizeof(unsigned int),
                          cudaMemcpyHostToDevice));
    CHECK_CUDA(cudaMemcpy(d_b, h_b, n * sizeof(unsigned int),
                          cudaMemcpyHostToDevice));

    ntt_device_inplace(d_a, n, 0);
    ntt_device_inplace(d_b, n, 0);

    int threads = 256;
    int blocks = (n + threads - 1) / threads;
    pointwise_mul_kernel<<<blocks, threads>>>(d_a, d_b, n);
    CHECK_CUDA(cudaGetLastError());
    CHECK_CUDA(cudaDeviceSynchronize());

    ntt_device_inplace(d_a, n, 1);

    CHECK_CUDA(cudaMemcpy(h_a, d_a, n * sizeof(unsigned int),
                          cudaMemcpyDeviceToHost));

    for (int i = 0; i < out_len; i++) {
        out[i] = h_a[i];
    }

    CHECK_CUDA(cudaFree(d_a));
    CHECK_CUDA(cudaFree(d_b));
    free(h_a);
    free(h_b);
}

static void poly_multiply_cpu(const unsigned int* a, int a_len,
                              const unsigned int* b, int b_len,
                              unsigned int* out) {
    int out_len = a_len + b_len - 1;

    for (int i = 0; i < out_len; i++) {
        out[i] = 0;
    }

    for (int i = 0; i < a_len; i++) {
        for (int j = 0; j < b_len; j++) {
            out[i + j] =
                (out[i + j] +
                 (unsigned int)(((unsigned long long)a[i] * b[j]) % MOD)) %
                MOD;
        }
    }
}

int main(void) {
    unsigned int a[] = {1, 2, 3, 4};
    unsigned int b[] = {5, 6, 7};

    int a_len = (int)(sizeof(a) / sizeof(a[0]));
    int b_len = (int)(sizeof(b) / sizeof(b[0]));
    int out_len = a_len + b_len - 1;

    unsigned int* gpu_out =
        (unsigned int*)malloc(out_len * sizeof(unsigned int));
    unsigned int* cpu_out =
        (unsigned int*)malloc(out_len * sizeof(unsigned int));

    if (gpu_out == NULL || cpu_out == NULL) {
        printf("Host memory allocation failed\n");
        return 1;
    }

    poly_multiply_gpu(a, a_len, b, b_len, gpu_out);
    poly_multiply_cpu(a, a_len, b, b_len, cpu_out);

    printf("A(x) coefficients: ");
    for (int i = 0; i < a_len; i++) {
        printf("%u ", a[i]);
    }
    printf("\n");

    printf("B(x) coefficients: ");
    for (int i = 0; i < b_len; i++) {
        printf("%u ", b[i]);
    }
    printf("\n");

    printf("GPU NTT multiply result: ");
    for (int i = 0; i < out_len; i++) {
        printf("%u ", gpu_out[i]);
    }
    printf("\n");

    printf("CPU expected result:     ");
    for (int i = 0; i < out_len; i++) {
        printf("%u ", cpu_out[i]);
    }
    printf("\n");

    int ok = 1;
    for (int i = 0; i < out_len; i++) {
        if (gpu_out[i] != cpu_out[i]) {
            ok = 0;
            printf("Mismatch at %d: gpu=%u cpu=%u\n", i, gpu_out[i],
                   cpu_out[i]);
            break;
        }
    }

    printf("Result: %s\n", ok ? "OK" : "FAIL");

    unsigned int sample[] = {1, 2, 3, 4, 0, 0, 0, 0};
    int sample_len = 8;

    ntt_gpu(sample, sample_len, 0);
    ntt_gpu(sample, sample_len, 1);

    printf("Forward + inverse NTT check: ");
    for (int i = 0; i < sample_len; i++) {
        printf("%u ", sample[i]);
    }
    printf("\n");

    free(gpu_out);
    free(cpu_out);

    return ok ? 0 : 1;
}
