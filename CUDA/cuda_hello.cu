#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <cuda_runtime.h>

#define BLOCK_SIZE 256

#define CHECK_CUDA(call)                                      \
    do {                                                      \
        cudaError_t err = call;                               \
        if (err != cudaSuccess) {                             \
            printf("CUDA error: %s at line %d\n",             \
                   cudaGetErrorString(err), __LINE__);        \
            exit(1);                                          \
        }                                                     \
    } while (0)

__global__ void block_sum_kernel(const float* input, float* block_sums, int n) {
    __shared__ float shared[BLOCK_SIZE];

    int tid = threadIdx.x;
    int global_idx = blockIdx.x * blockDim.x + threadIdx.x;

    float value = 0.0f;

    if (global_idx < n) {
        value = input[global_idx];       // global memory read
    }

    shared[tid] = value;                 // shared memory write
    __syncthreads();

    for (int stride = blockDim.x / 2; stride > 0; stride /= 2) {
        if (tid < stride) {
            shared[tid] += shared[tid + stride];
        }

        __syncthreads();
    }

    if (tid == 0) {
        block_sums[blockIdx.x] = shared[0];   // global memory write
    }
}

__global__ void transpose_naive(float* out, const float* in, int width, int height)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;

    if (col < width && row < height)
    {
        out[col * height + row] = in[row * width + col];
    }
}

#define TILE_DIM 32
#define BLOCK_ROWS 8

__global__ void transpose_shared(float* out, const float* in, int width, int height)
{
    __shared__ float tile[TILE_DIM][TILE_DIM + 1];

    int x = blockIdx.x * TILE_DIM + threadIdx.x;
    int y = blockIdx.y * TILE_DIM + threadIdx.y;

    for (int j = 0; j < TILE_DIM; j += BLOCK_ROWS)
    {
        if (x < width && y + j < height)
        {
            tile[threadIdx.y + j][threadIdx.x] = in[(y + j) * width + x];
        }
    }

    __syncthreads();

    x = blockIdx.y * TILE_DIM + threadIdx.x;
    y = blockIdx.x * TILE_DIM + threadIdx.y;

    for (int j = 0; j < TILE_DIM; j += BLOCK_ROWS) {
        if (x < height && y + j < width) {
            out[(y + j) * height + x] = tile[threadIdx.x][threadIdx.y + j];
        }
    }
}



int main(void) {
    int n = 1 << 20;   // 1,048,576
    int blocks = (n + BLOCK_SIZE - 1) / BLOCK_SIZE;

    float* h_input = (float*)malloc(n * sizeof(float));
    float* h_block_sums = (float*)malloc(blocks * sizeof(float));

    if (h_input == NULL || h_block_sums == NULL) {
        printf("Host memory allocation failed\n");
        return 1;
    }

    for (int i = 0; i < n; i++) {
        h_input[i] = 1.0f;
    }

    float* d_input = NULL;
    float* d_block_sums = NULL;

    CHECK_CUDA(cudaMalloc((void**)&d_input, n * sizeof(float)));
    CHECK_CUDA(cudaMalloc((void**)&d_block_sums, blocks * sizeof(float)));

    CHECK_CUDA(cudaMemcpy(
        d_input,
        h_input,
        n * sizeof(float),
        cudaMemcpyHostToDevice
    ));

    block_sum_kernel<<<blocks, BLOCK_SIZE>>>(d_input, d_block_sums, n);

    CHECK_CUDA(cudaGetLastError());
    CHECK_CUDA(cudaDeviceSynchronize());

    CHECK_CUDA(cudaMemcpy(h_block_sums, d_block_sums, blocks * sizeof(float), cudaMemcpyDeviceToHost));

    float gpu_sum = 0.0f;

    for (int i = 0; i < blocks; i++) {
        gpu_sum += h_block_sums[i];
    }

    float expected = (float)n;

    printf("GPU result: %.1f\n", gpu_sum);
    printf("Expected:   %.1f\n", expected);

    if (fabsf(gpu_sum - expected) < 1e-3f) {
        printf("Result OK\n");
    } else {
        printf("Result mismatch\n");
    }

    CHECK_CUDA(cudaFree(d_input));
    CHECK_CUDA(cudaFree(d_block_sums));

    free(h_input);
    free(h_block_sums);

    return 0;
}