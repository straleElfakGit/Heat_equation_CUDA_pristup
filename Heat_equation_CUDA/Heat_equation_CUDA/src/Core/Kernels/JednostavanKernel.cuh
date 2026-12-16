#ifndef JEDNOSTAVAN_KERNEL_H
#define JEDNOSTAVAN_KERNEL_H

#include "Kernel.cuh"

class JednostavanKernel : public Kernel
{
public:
	JednostavanKernel(dim3 gridSizeP, dim3 blockSizeP);
	JednostavanKernel(int nx, int ny);

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;

	virtual std::string kernelName() const override;
};

#endif // !JEDNOSTAVAN_KERNEL_H
