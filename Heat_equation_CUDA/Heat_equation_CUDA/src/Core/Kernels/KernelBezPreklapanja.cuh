#ifndef KERNAL_BEZ_PREKLAPANJA_H
#define KERNAL_BEZ_PREKLAPANJA_H

#include "Kernel.cuh"

class KernelBezPreklapanja : public Kernel
{
public:
	KernelBezPreklapanja(dim3 gridSizeP, dim3 blockSizeP);
	KernelBezPreklapanja(int nx, int ny);

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) override;

	virtual std::string kernelName() const override;
};

#endif // !KERNAL_BEZ_PREKLAPANJA_H
