#ifndef IMAGE_IO_H
#define IMAGE_IO_H

#include <string>

class ImageIO
{
private:
	static void convertValueToColor(float t, unsigned char* rgb);

public:
	static void saveResults(float* Un, int n, int nx, int ny, float vmin, float vmax, const std::string& runDir);

};

#endif // !IMAGE_IO_H

