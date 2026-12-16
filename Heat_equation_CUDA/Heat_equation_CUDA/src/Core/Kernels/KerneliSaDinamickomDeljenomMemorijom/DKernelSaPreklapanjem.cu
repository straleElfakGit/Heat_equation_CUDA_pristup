#include "DKernelSaPoklapanjem.cuh"

__global__ void dEvolveToNextStepWithColision(float* Un, float* Unp1, int nx, int ny, float aTimesDt_dx2, float aTimesDt_dy2)
{
	extern __shared__ float s[];
	int blockSizeX = blockDim.x;
	int blockSizeY = blockDim.y;
	int localX = threadIdx.x;
	int localY = threadIdx.y;
	int globalX = localX + (blockSizeX - 2) * blockIdx.x;
	int globalY = localY + (blockSizeY - 2) * blockIdx.y;

	if (globalX < nx && globalY < ny)
		s[localY * blockSizeX + localX] = Un[globalY * nx + globalX];

	__syncthreads();

	if (localX > 0 && localX < blockSizeX - 1 &&
		localY > 0 && localY < blockSizeY - 1 &&
		globalX < nx - 1 && globalY < ny - 1)
	{
		float uij = s[localY * blockSizeX  + localX];
		float uim1j = s[(localY - 1) * blockSizeX + localX];
		float uijm1 = s[localY * blockSizeX + localX - 1];
		float uip1j = s[(localY + 1) * blockSizeX + localX];
		float uijp1 = s[localY * blockSizeX + localX + 1];

		Unp1[globalY * nx + globalX] = uij + ((uim1j - 2.0f * uij + uip1j) * aTimesDt_dy2 + (uijm1 - 2.0f * uij + uijp1) * aTimesDt_dx2);
	}
}

DKernelSaPreklapanjem::DKernelSaPreklapanjem(dim3 gridSizeP, dim3 blockSizeP) : Kernel(gridSizeP, blockSizeP) { }

DKernelSaPreklapanjem::DKernelSaPreklapanjem(int nx, int ny, dim3 block) :
	Kernel(dim3(ceilDiv(nx - 2, block.x - 2), ceilDiv(ny - 2, block.y - 2)), block) { }

void DKernelSaPreklapanjem::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	int shmem = blockSizeV.x * blockSizeV.y * sizeof(float);
	dEvolveToNextStepWithColision << <gridSizeV, blockSizeV, shmem >> > (d_Un, d_Unp1, nx, ny, aTimesDt / dx2, aTimesDt / dy2);
}

std::string DKernelSaPreklapanjem::kernelName() const
{
	return "_DKernelSaPreklapanjem";
}