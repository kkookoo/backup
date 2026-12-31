#ifndef VECTOR_OPERATION_H
#define VECTOR_OPERATION_H

#include <cuda_runtime.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdio.h>

#define CHECK_CUDA(call) do {                                      \
    cudaError_t err = call;                                        \
    if (err != cudaSuccess) {                                      \
        printf("CUDA error: %s at line %d\n",                      \
               cudaGetErrorString(err), __LINE__);                 \
        exit(1);                                                   \
    }                                                             \
} while (0)

__global__ void vector_add(const float* a, const float* b, float* c, int n);
__global__ void array_scale(const float* input, float* output, float scale, int n);

#endif
