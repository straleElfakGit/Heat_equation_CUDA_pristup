#include "UtilFunctions.h"
#include <stdio.h>

void UtilFunctions::printMatrix(float* mat, int m, int n)
{
	for (int i = 0; i < m; i++) {
		for (int j = 0; j < n; j++)
			printf("%6.2f ", mat[i * n + j]);
		printf("\n");
	}
}
