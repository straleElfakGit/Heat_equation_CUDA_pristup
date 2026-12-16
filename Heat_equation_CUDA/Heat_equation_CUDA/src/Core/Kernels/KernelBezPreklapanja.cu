#include "KernelBezPreklapanja.cuh"

#define BLOCK_SIZE_X 32
#define BLOCK_SIZE_Y 32

__global__ void evolveToNextStep(float* Un, float* Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt)
{
	__shared__ float s_Un[BLOCK_SIZE_Y + 2][BLOCK_SIZE_X + 2];
	int localX = threadIdx.x + 1;
	int localY = threadIdx.y + 1;
	int globalX = localX + blockDim.x * blockIdx.x;
	int globalY = localY + blockDim.y * blockIdx.y;

	if (globalX < nx && globalY < ny)
	{
		s_Un[localY][localX] = Un[globalY * nx + globalX];
		if (localX == 1) // levo
			s_Un[localY][0] = Un[globalY * nx + globalX - 1];

		if (localY == 1) // gore
			s_Un[0][localX] = Un[(globalY - 1) * nx + globalX];

		if (localX == BLOCK_SIZE_X && globalX < nx - 1 && globalY < ny - 1) // desno, ovaj ne mora da postoji, zbog velicine matrice
			s_Un[localY][BLOCK_SIZE_X + 1] = Un[globalY * nx + globalX + 1];

		if (localY == BLOCK_SIZE_Y && globalX < nx - 1 && globalY < ny - 1) // dole, ovaj nee mora da postoji, zbog velicine matrice
			s_Un[BLOCK_SIZE_Y + 1][localX] = Un[(globalY + 1) * nx + globalX];
	}

	__syncthreads();

	if (globalX < nx - 1 && globalY < ny - 1)
	{
		float uij = s_Un[localY][localX];
		float uim1j = s_Un[localY - 1][localX];
		float uijm1 = s_Un[localY][localX - 1];
		float uip1j = s_Un[localY + 1][localX];
		float uijp1 = s_Un[localY][localX + 1];

		Unp1[globalY * nx + globalX] = uij + aTimesDt * ((uim1j - 2.0f * uij + uip1j) / dy2 + (uijm1 - 2.0f * uij + uijp1) / dx2);
	}
}

KernelBezPreklapanja::KernelBezPreklapanja(dim3 gridSizeP, dim3 blockSizeP): Kernel(gridSizeP, blockSizeP) { }

KernelBezPreklapanja::KernelBezPreklapanja(int nx, int ny)
{
	int internalNx = nx - 2;
	int internalNy = ny - 2;
	gridSizeV.x = (internalNx + BLOCK_SIZE_X - 1) / BLOCK_SIZE_X;
	gridSizeV.y = (internalNy + BLOCK_SIZE_Y - 1) / BLOCK_SIZE_Y;
	blockSizeV = dim3(BLOCK_SIZE_X, BLOCK_SIZE_Y);
}

void KernelBezPreklapanja::launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny, float dx2, float dy2, float aTimesDt) 
{
	evolveToNextStep << <gridSizeV, blockSizeV>> > (d_Un, d_Unp1, nx, ny, dx2, dy2, aTimesDt);
}

std::string KernelBezPreklapanja::kernelName() const
{
	return "_KernelBezPreklapanja";
}