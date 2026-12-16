#ifndef KERNEL_SA_PREKLAPANJA_H
#define KERNEL_SA_PREKLAPANJA_H

#include "Kernel.cuh"

class KernelSaPreklapanjem : public Kernel
{
public:
	KernelSaPreklapanjem(dim3 gridSizeP, dim3 blockSizeP);
	KernelSaPreklapanjem(int nx, int ny);

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;
	virtual std::string kernelName() const override;
};

#endif // !KERNEL_SA_PREKLAPANJA_H
