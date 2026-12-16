#ifndef HEAT_SIMULATOR_H
#define HEAT_SIMULATOR_H

#include "Kernels/Kernel.cuh"

class HeatSimulation
{
private:
	int nx;
	int ny;
	float dx2;
	float dy2;
	float aTimesDt;
	float* d_Un;
	float* d_Unp1;
	Kernel& kernel;

public:
	HeatSimulation(int nx, int ny, float a, float dx, float dy, float* h_U0, Kernel& kernel);
	~HeatSimulation();

	HeatSimulation(const HeatSimulation&) = delete;
	HeatSimulation& operator=(const HeatSimulation&) = delete;

	void step();
	void synchronize();
	void copyToHost(float* hostBuf) const;
};

#endif // !HEAT_SIMULATOR_H
