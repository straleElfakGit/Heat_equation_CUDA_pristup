#include "HeatSimulator.h"
#include "CudaCheck.h"
#include <algorithm>

HeatSimulation::HeatSimulation(int nx, int ny, float a, float dx, float dy, float* h_U0, Kernel& kernel) :
	nx(nx), ny(ny), dx2(dx* dx), dy2(dy* dy), kernel(kernel)
{
	float dt = dx2 * dy2 / (2.0f * a * (dx2 + dy2));
	aTimesDt = a * dt;

	size_t bytes = (size_t)nx * ny * sizeof(float);
	CUDA_CHECK(cudaMalloc((void**)&d_Un, bytes));
	CUDA_CHECK(cudaMalloc((void**)&d_Unp1, bytes));
	CUDA_CHECK(cudaMemcpy(d_Un, h_U0, bytes, cudaMemcpyHostToDevice));
	CUDA_CHECK(cudaMemcpy(d_Unp1, h_U0, bytes, cudaMemcpyHostToDevice));
}

HeatSimulation::~HeatSimulation()
{
	cudaFree(d_Un);
	cudaFree(d_Unp1);
}

void HeatSimulation::step()
{
	kernel.launchEvolve(d_Un, d_Unp1, nx, ny, dx2, dy2, aTimesDt);
	CUDA_CHECK(cudaGetLastError());
	std::swap(d_Un, d_Unp1);
}

void HeatSimulation::synchronize()
{
	CUDA_CHECK(cudaDeviceSynchronize());
}

void HeatSimulation::copyToHost(float* hostBuf) const
{
	CUDA_CHECK(cudaMemcpy(hostBuf, d_Un, (size_t)nx * ny * sizeof(float), cudaMemcpyDeviceToHost));
}