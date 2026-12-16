#ifndef D_KERNAL_BEZ_PREKLAPANJA_H
#define D_KERNAL_BEZ_PREKLAPANJA_H

#include "Kernels/Kernel.cuh"

class DKernelBezPreklapanja : public Kernel
{
public:
	DKernelBezPreklapanja(dim3 gridSizeP, dim3 blockSizeP);
	DKernelBezPreklapanja(int nx, int ny, dim3 block = dim3(32, 8));

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;

	virtual std::string kernelName() const override;
};

#endif // !D_KERNAL_BEZ_PREKLAPANJA_H
