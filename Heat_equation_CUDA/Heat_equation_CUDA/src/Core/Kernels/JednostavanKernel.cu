#include "JednostavanKernel.cuh"

#define BLOCK_SIZE_X 32
#define BLOCK_SIZE_Y 32

__global__ void evolveToNextStepJednostavno(float* Un, float* Unp1, int nx, int ny, float aTimesDt_dx2, float aTimesDt_dy2)
{
	int localX = threadIdx.x + 1;
	int localY = threadIdx.y + 1;
	int globalX = localX + blockDim.x * blockIdx.x;
	int globalY = localY + blockDim.y * blockIdx.y;

	if (globalX < nx - 1 && globalY < ny - 1)
	{
		float uij = Un[globalY * nx + globalX];
		float uim1j = Un[(globalY - 1) * nx + globalX];
		float uijm1 = Un[globalY * nx + globalX - 1];
		float uip1j = Un[(globalY + 1) * nx + globalX];
		float uijp1 = Un[globalY * nx + globalX + 1];

		Unp1[globalY * nx + globalX] = uij + ((uim1j - 2.0f * uij + uip1j) * aTimesDt_dy2 + (uijm1 - 2.0f * uij + uijp1) * aTimesDt_dx2);
	}
}

JednostavanKernel::JednostavanKernel(dim3 gridSizeP, dim3 blockSizeP) : Kernel(gridSizeP, blockSizeP) { }

JednostavanKernel::JednostavanKernel(int nx, int ny)
{
	int internalNx = nx - 2;
	int internalNy = ny - 2;
	gridSizeV.x = (internalNx + BLOCK_SIZE_X - 1) / BLOCK_SIZE_X;
	gridSizeV.y = (internalNy + BLOCK_SIZE_Y - 1) / BLOCK_SIZE_Y;
	blockSizeV = dim3(BLOCK_SIZE_X, BLOCK_SIZE_Y);
}

void JednostavanKernel::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	evolveToNextStepJednostavno << <gridSizeV, blockSizeV >> > (d_Un, d_Unp1, nx, ny, aTimesDt / dx2, aTimesDt / dy2);
}

std::string JednostavanKernel::kernelName() const
{
	return "_JednostavanKernel";
}