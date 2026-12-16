#include "MatrixGenerator.h"
#include "Kernels/KernelBezPreklapanja.cuh"
#include "Kernels/KernelSaPreklapanjem.cuh"
#include "Kernels/JednostavanKernel.cuh"
#include "Kernels/KerneliSaDinamickomDeljenomMemorijom/DKernelSaPoklapanjem.cuh"
#include "Kernels/KerneliSaDinamickomDeljenomMemorijom/DKernelBezPreklapanja.cuh"
#include "Kernels/JednostavanKernelSaPromenljivimBlokovima.cuh"
#include "HeatSimulator.h"
#include "ImageIO.h"
#include "FileManager.h"

#include <chrono>
#include <stdlib.h>

void simulateHeatPropagation(int nx, int ny, float a, float dx, float dy, int numSteps, int outputEvery, bool upisiUFajl = true)
{
	float* h_Un = (float*)malloc((size_t)(nx * ny * sizeof(float)));
	//MatrixGenerator::generateBorderByValue(h_Un, nx, ny, 20.0f);
	MatrixGenerator::generateBorderWithDifferenetValues(h_Un, nx, ny, 85.0f, 5.0f, 70.0f, 20.0f);
	MatrixGenerator::generateInternalU_Disk(h_Un, nx, ny, 65.0f, 25.0f);

	//MatrixGenerator::generateRandom(h_Un, nx, ny, 4.0f, 65.0f);

	//DKernelBezPreklapanja kernel(nx, ny, dim3(32, 8));
	//JednostavanKernel kernel(nx, ny);
	JednostavanKernelSaPromenljivimBlokovima kernel(nx, ny, dim3(32, 8));
	HeatSimulation simulator(nx, ny, a, dx, dy, h_Un, kernel);

	using clock_t_ = std::chrono::high_resolution_clock;

	double elapsed = 0.0;
	auto segStart = clock_t_::now();

	std::string runDir = FileManager::createDirectory(kernel.kernelName());

	printf("Sve je pripremnjeno za simulaciju.\n");
	for (int n = 0; n < numSteps; n++)
	{
		simulator.step();
		if (n % outputEvery == 0)
		{
			printf("Korak %d/%d (%.2f)\n", n, numSteps, (float)(n) / (numSteps) * 100.0f);
			if (upisiUFajl) 
			{
				simulator.synchronize();
				elapsed += std::chrono::duration<double>(clock_t_::now() - segStart).count();
				simulator.copyToHost(h_Un);
				ImageIO::saveResults(h_Un, n, nx, ny, 4.0f, 85.0f, runDir);
				segStart = clock_t_::now();
			}
		}
	}

	simulator.synchronize();
	elapsed += std::chrono::duration<double>(clock_t_::now() - segStart).count();

	printf("n = %d\nnx = %d\nny = %d\nVreme izvrsenja: %lf sekundi.\n", numSteps, nx, ny, elapsed);


	free(h_Un);
}

int main()
{
	int nx = 1000;
	int ny = 1000;

	float a = 0.7;

	float dx = 0.01, dy = 0.01;

	int numSteps = 25000;
	int outputEvery = 500;

	simulateHeatPropagation(nx, ny, a, dx, dy, numSteps, outputEvery);

    return 0;
}

