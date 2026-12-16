#include "JednostavanKernelSaPromenljivimBlokovima.cuh"

__global__ void evolveToNextStepJednostavnoSaPromenljivimBlokovima(float* Un, float* Unp1, int nx, int ny, float aTimesDt_dx2, float aTimesDt_dy2)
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

JednostavanKernelSaPromenljivimBlokovima::JednostavanKernelSaPromenljivimBlokovima(dim3 gridSizeP, dim3 blockSizeP) : Kernel(gridSizeP, blockSizeP) { }

JednostavanKernelSaPromenljivimBlokovima::JednostavanKernelSaPromenljivimBlokovima(int nx, int ny, dim3 block)
{
	int internalNx = nx - 2;
	int internalNy = ny - 2;
	gridSizeV.x = (internalNx + block.x - 1) / block.x;
	gridSizeV.y = (internalNy + block.y - 1) / block.y;
	blockSizeV = dim3(block.x, block.y);
}

void JednostavanKernelSaPromenljivimBlokovima::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	evolveToNextStepJednostavnoSaPromenljivimBlokovima << <gridSizeV, blockSizeV >> > (d_Un, d_Unp1, nx, ny, aTimesDt / dx2, aTimesDt / dy2);
}

std::string JednostavanKernelSaPromenljivimBlokovima::kernelName() const
{
	return "_JednostavanKernelSaPromenljivimBlokovima";
}