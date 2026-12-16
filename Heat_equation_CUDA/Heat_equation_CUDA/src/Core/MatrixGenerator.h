#ifndef MATRIX_GENERATOR_H
#define MATRIX_GENERATOR_H

class MatrixGenerator 
{
private:
	static float getRandomNumberInRange(float minValue, float maxValue);

public:
	static void MatrixGenerator::setSeed(unsigned int seed);
	static void generateBorderByValue(float* mat, int nx, int ny, float value);
	static void generateBorderWithDifferenetValues(float* mat, int nx, int ny,
		float gore, float dole, float desno, float levo);
	static void generateInternalU_Disk(float* mat, int nx, int ny, float diskValue = 65.0f, float secondaryValue = 4.0f);
	static void generateRandom(float* mat, int nx, int ny, float minValue = 1.0f, float maxValue = 100.0f);
};

#endif // !MATRIX_GENERATOR_H
