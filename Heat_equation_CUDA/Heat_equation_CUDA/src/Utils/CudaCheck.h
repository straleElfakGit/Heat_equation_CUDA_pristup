#ifndef CUDA_CHECK_H
#define CUDA_CHECK_H

#include <cstdio>
#include <cstdlib>
#include "cuda_runtime.h"

#define CUDA_CHECK(call) do { \
	cudaError_t err_ = (call); \
	if (err_ != cudaSuccess) { \
		printf("CUDA greska %s:%d: %s\n", __FILE__, __LINE__, cudaGetErrorString(err_)); \
		exit(1); \
	} } while (0)

#endif // !CUDA_CHECK_H

