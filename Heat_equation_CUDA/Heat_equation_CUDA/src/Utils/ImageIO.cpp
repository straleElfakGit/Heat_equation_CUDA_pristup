#include <cmath>
#include "ImageIO.h"
#include "cuda_runtime.h"
#include "FileManager.h"
#include "stb_image_write.h"

void ImageIO::convertValueToColor(float t, unsigned char* rgb)
{
	t = fminf(fmaxf(t, 0.0f), 1.0f);
	float r = fminf(fmaxf(1.5f - fabsf(4.0f * t - 3.0f), 0.0f), 1.0f);
	float g = fminf(fmaxf(1.5f - fabsf(4.0f * t - 2.0f), 0.0f), 1.0f);
	float b = fminf(fmaxf(1.5f - fabsf(4.0f * t - 1.0f), 0.0f), 1.0f);
	rgb[0] = (unsigned char)(255.0f * r);
	rgb[1] = (unsigned char)(255.0f * g);
	rgb[2] = (unsigned char)(255.0f * b);
}

void ImageIO::saveResults(float* Un, int n, int nx, int ny, float vmin, float vmax, const std::string& runDir)
{
	cudaError_t errorCode = cudaGetLastError();
	if (errorCode != cudaSuccess) {
		printf("Cuda error %d: %s\n", errorCode, cudaGetErrorString(errorCode));
		exit(0);
	}

	unsigned char* img = (unsigned char*)malloc((size_t)nx * ny * 3);
	for (int k = 0; k < nx * ny; k++)
		ImageIO::convertValueToColor((Un[k] - vmin) / (vmax - vmin), &img[3 * k]);

	std::string filename = FileManager::makeFileName(runDir, n);
	if (!stbi_write_png(filename.c_str(), nx, ny, 3, img, nx * 3))
		printf("Neuspesno cuvanje: %s\n", filename.c_str());

	free(img);
}