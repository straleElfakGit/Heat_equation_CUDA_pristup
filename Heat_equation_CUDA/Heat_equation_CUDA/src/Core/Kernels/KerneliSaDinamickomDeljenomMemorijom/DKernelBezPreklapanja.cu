#include "DKernelBezPreklapanja.cuh"

__global__ void dEvolveToNextStep(float* Un, float* Unp1, int nx, int ny, float aTimesDt_dx2, float aTimesDt_dy2)
{
	extern __shared__ float s_Un[];
	int blockSizeX = blockDim.x;
	int blockSizeY = blockDim.y;
	int localX = threadIdx.x + 1;
	int localY = threadIdx.y + 1;
	int sw = blockSizeX + 2;
	int globalX = localX + blockDim.x * blockIdx.x;
	int globalY = localY + blockDim.y * blockIdx.y;

	if (globalX < nx && globalY < ny)
	{
		s_Un[localY * sw + localX] = Un[globalY * nx + globalX];
		if (localX == 1) // levo
			s_Un[localY * sw + 0] = Un[globalY * nx + globalX - 1];

		if (localY == 1) // gore
			s_Un[0 * sw + localX] = Un[(globalY - 1) * nx + globalX];

		if (localX == blockSizeX && globalX < nx - 1 && globalY < ny - 1) // desno, ovaj ne mora da postoji, zbog velicine matrice
			s_Un[localY * sw + blockSizeX + 1] = Un[globalY * nx + globalX + 1];

		if (localY == blockSizeY && globalX < nx - 1 && globalY < ny - 1) // dole, ovaj nee mora da postoji, zbog velicine matrice
			s_Un[(blockSizeY + 1) * sw + localX] = Un[(globalY + 1) * nx + globalX];
	}

	__syncthreads();

	if (globalX < nx - 1 && globalY < ny - 1)
	{
		float uij = s_Un[localY * sw + localX];
		float uim1j = s_Un[(localY - 1) * sw + localX];
		float uijm1 = s_Un[localY * sw + localX - 1];
		float uip1j = s_Un[(localY + 1) * sw + localX];
		float uijp1 = s_Un[localY * sw + localX + 1];

		Unp1[globalY * nx + globalX] = uij + ((uim1j - 2.0f * uij + uip1j) * aTimesDt_dy2 + (uijm1 - 2.0f * uij + uijp1) * aTimesDt_dx2);
	}
}

DKernelBezPreklapanja::DKernelBezPreklapanja(dim3 gridSizeP, dim3 blockSizeP) : Kernel(gridSizeP, blockSizeP) { }

DKernelBezPreklapanja::DKernelBezPreklapanja(int nx, int ny, dim3 block)
	: Kernel(dim3(ceilDiv(nx, block.x), ceilDiv(ny, block.y)), block) { }


void DKernelBezPreklapanja::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	int shmem = (blockSizeV.x + 2) * (blockSizeV.y + 2) * sizeof(float);
	dEvolveToNextStep << <gridSizeV, blockSizeV, shmem>> > (d_Un, d_Unp1, nx, ny, aTimesDt / dx2, aTimesDt / dy2);
}

std::string DKernelBezPreklapanja::kernelName() const
{
	return "_DKernelBezPreklapanja";
}