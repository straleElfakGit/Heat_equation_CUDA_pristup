#include <random>
#include <algorithm>
#include "MatrixGenerator.h"

namespace {
	std::mt19937& engine()
	{
		static std::mt19937 gen{ std::random_device{}() };
		return gen;
	}
}

void MatrixGenerator::generateBorderByValue(float* mat, int nx, int ny, float value)
{
	for (int i = 0; i < ny; i++) {
		mat[i * nx] = value;
		mat[(i + 1) * nx - 1] = value;
	}

	for (int j = 0; j < nx; j++) {
		mat[j] = value;
		mat[(ny - 1) * nx + j] = value;
	}
}

void MatrixGenerator::generateBorderWithDifferenetValues(float* mat, int nx, int ny,
	float gore, float dole, float desno, float levo)
{
	for (int i = 0; i < ny; i++) {
		mat[i * nx] = levo;
		mat[(i + 1) * nx - 1] = desno;
	}

	for (int j = 0; j < nx; j++) {
		mat[j] = gore;
		mat[(ny - 1) * nx + j] = dole;
	}
}

void MatrixGenerator::generateInternalU_Disk(float* mat, int nx, int ny, float diskValue, float secondaryValue)
{
	int nx2 = nx >> 1;
	int ny2 = ny >> 1;
	float radius2 = (nx / 6.0) * (nx / 6.0);
	for (int i = 1; i < ny - 1; i++) {
		for (int j = 1; j < nx - 1; j++) {
			float distanceFromOrigin2 = (j - nx2) * (j - nx2) + (i - ny2) * (i - ny2);
			if (distanceFromOrigin2 < radius2)
				mat[i * nx + j] = diskValue;
			else
				mat[i * nx + j] = secondaryValue;
		}
	}
}

void MatrixGenerator::setSeed(unsigned int seed)
{
	engine().seed(seed);
}

void MatrixGenerator::generateRandom(float* mat, int nx, int ny, float minValue, float maxValue)
{
	for (int i = 0; i < ny; i++)
		for (int j = 0; j < nx; j++)
			mat[i * nx + j] = MatrixGenerator::getRandomNumberInRange(minValue, maxValue);
}

float MatrixGenerator::getRandomNumberInRange(float minValue, float maxValue)
{
	if (minValue > maxValue)
		std::swap(minValue, maxValue);

	std::uniform_real_distribution<float> dist(minValue, maxValue);
	return dist(engine());
}