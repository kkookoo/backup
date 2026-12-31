#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>
#include "vector_operation.cuh"

#define CHECK_CUDA(call)                                                    \
    do {                                                                    \
        cudaError_t err = call;                                             \
        if (err != cudaSuccess) {                                           \
            printf("CUDA error: %s at line %d\n", cudaGetErrorString(err), \
                   __LINE__);                                               \
            exit(1);                                                        \
        }                                                                   \
    } while (0)

__global__ void vector_add(const float* a, const float* b, float* c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < n) {
        c[i] = a[i] + b[i];
    }
}

int main(void) {
    int n = 10000000;
    size_t bytes = (size_t)n * sizeof(float);

    float* h_a = (float*)malloc(bytes);
    float* h_b = (float*)malloc(bytes);
    float* h_c = (float*)malloc(bytes);

    if (h_a == NULL || h_b == NULL || h_c == NULL) {
        printf("Host memory allocation failed\n");
        return 1;
    }

    for (int i = 0; i < n; i++) {
        h_a[i] = 1.0f;
        h_b[i] = 2.0f;
    }

    float* d_a = NULL;
    float* d_b = NULL;
    float* d_c = NULL;

    CHECK_CUDA(cudaMalloc((void**)&d_a, bytes));
    CHECK_CUDA(cudaMalloc((void**)&d_b, bytes));
    CHECK_CUDA(cudaMalloc((void**)&d_c, bytes));

    CHECK_CUDA(cudaMemcpy(d_a, h_a, bytes, cudaMemcpyHostToDevice));
    CHECK_CUDA(cudaMemcpy(d_b, h_b, bytes, cudaMemcpyHostToDevice));

    int threads = 256;
    int blocks = (n + threads - 1) / threads;

    vector_add<<<blocks, threads>>>(d_a, d_b, d_c, n);

    CHECK_CUDA(cudaGetLastError());
    CHECK_CUDA(cudaDeviceSynchronize());

    CHECK_CUDA(cudaMemcpy(h_c, d_c, bytes, cudaMemcpyDeviceToHost));

    int ok = 1;
    for (int i = 0; i < n; i++) {
        if (h_c[i] != 3.0f) {
            ok = 0;
            printf("Mismatch at index %d: %f\n", i, h_c[i]);
            break;
        }
    }

    printf("N: %d\n", n);
    printf("Blocks: %d\n", blocks);
    printf("Threads per block: %d\n", threads);
    printf("Result: %s\n", ok ? "OK" : "FAIL");

    CHECK_CUDA(cudaFree(d_a));
    CHECK_CUDA(cudaFree(d_b));
    CHECK_CUDA(cudaFree(d_c));

    free(h_a);
    free(h_b);
    free(h_c);

    return ok ? 0 : 1;
}


__global__ void array_scale(const float* input, float* output, float scale, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < n) {
        output[i] = input[i] * scale;
    }
}