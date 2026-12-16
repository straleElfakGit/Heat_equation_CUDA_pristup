#include "KernelSaPreklapanjem.cuh"

#define BLOCK_SIZE_X 32
#define BLOCK_SIZE_Y 32

__global__ void evolveToNextStepWithColision(float* Un, float* Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	__shared__ float s_Un[BLOCK_SIZE_Y][BLOCK_SIZE_X];
	int localX = threadIdx.x;
	int localY = threadIdx.y;
	int globalX = localX + (BLOCK_SIZE_X - 2) * blockIdx.x;
	int globalY = localY + (BLOCK_SIZE_Y - 2) * blockIdx.y;

	if (globalX < nx && globalY < ny)
		s_Un[localY][localX] = Un[globalY * nx + globalX];

	__syncthreads();

	if (localX > 0 && localX < BLOCK_SIZE_X - 1 &&
		localY > 0 && localY < BLOCK_SIZE_Y - 1 &&
		globalX < nx - 1 && globalY < ny - 1)
	{
		float uij = s_Un[localY][localX];
		float uim1j = s_Un[localY - 1][localX];
		float uijm1 = s_Un[localY][localX - 1];
		float uip1j = s_Un[localY + 1][localX];
		float uijp1 = s_Un[localY][localX + 1];

		Unp1[globalY * nx + globalX] = uij + aTimesDt * ((uim1j - 2.0f * uij + uip1j) / dy2 + (uijm1 - 2.0f * uij + uijp1) / dx2);
	}
}

KernelSaPreklapanjem::KernelSaPreklapanjem(dim3 gridSizeP, dim3 blockSizeP) : Kernel(gridSizeP, blockSizeP) { }

KernelSaPreklapanjem::KernelSaPreklapanjem(int nx, int ny)
{
	int internalNx = nx - 2;
	int internalNy = ny - 2;
	int internalBlockSizeX = BLOCK_SIZE_X - 2;
	int internalBlockSizeY = BLOCK_SIZE_Y - 2;
	gridSizeV.x = (internalNx + internalBlockSizeX - 1) / internalBlockSizeX;
	gridSizeV.y = (internalNy + internalBlockSizeY - 1) / internalBlockSizeY;
	blockSizeV = dim3(BLOCK_SIZE_X, BLOCK_SIZE_Y);
}

void KernelSaPreklapanjem::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	evolveToNextStepWithColision << <gridSizeV, blockSizeV >> > (d_Un, d_Unp1, nx, ny, dx2, dy2, aTimesDt);
}

std::string KernelSaPreklapanjem::kernelName() const
{
	return "_KernelSaPreklapanjem";
}