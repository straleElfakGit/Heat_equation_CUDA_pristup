#ifndef D_KERNEL_SA_PREKLAPANJA_H
#define D_KERNEL_SA_PREKLAPANJA_H

#include "Kernels/Kernel.cuh"

class DKernelSaPreklapanjem : public Kernel
{
public:
	DKernelSaPreklapanjem(dim3 gridSizeP, dim3 blockSizeP);
	DKernelSaPreklapanjem(int nx, int ny, dim3 block = dim3(32, 8));

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;
	virtual std::string kernelName() const override;
};

#endif // !KERNEL_SA_PREKLAPANJA_H
