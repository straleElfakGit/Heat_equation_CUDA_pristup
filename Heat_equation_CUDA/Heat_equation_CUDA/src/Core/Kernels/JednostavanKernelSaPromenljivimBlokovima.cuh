#ifndef JEDNOSTAVAN_KERNEL_SA_PROMENLJIVIM_BLOKOVIMA_H
#define JEDNOSTAVAN_KERNEL_SA_PROMENLJIVIM_BLOKOVIMA_H

#include "Kernel.cuh"

class JednostavanKernelSaPromenljivimBlokovima : public Kernel
{
public:
	JednostavanKernelSaPromenljivimBlokovima(dim3 gridSizeP, dim3 blockSizeP);
	JednostavanKernelSaPromenljivimBlokovima(int nx, int ny, dim3 block = dim3(32, 8));

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;

	virtual std::string kernelName() const override;
};

#endif // !JEDNOSTAVAN_KERNEL_SA_PROMENLJIVIM_BLOKOVIMA_H
