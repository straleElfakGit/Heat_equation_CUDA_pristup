#ifndef KERNEL_H
#define KERNEL_H

#include <string>
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

class Kernel
{
protected:
	dim3 gridSizeV;
	dim3 blockSizeV;

	static int ceilDiv(int a, int b) { return (a + b - 1) / b; }

public:
	Kernel(
		dim3 gridSizeP = dim3(1, 1, 1), 
		dim3 blockSizeP = dim3(1, 1, 1)) : gridSizeV(gridSizeP), blockSizeV(blockSizeP) 
	{ };
	virtual ~Kernel() = default;

	virtual void launchEvolve(float* d_Un, float* d_Unp1, int nx, int ny,
		float dx2, float dy2, float aTimesDt) = 0;
	virtual std::string kernelName() const = 0;
};

#endif // !KERNEL_H
