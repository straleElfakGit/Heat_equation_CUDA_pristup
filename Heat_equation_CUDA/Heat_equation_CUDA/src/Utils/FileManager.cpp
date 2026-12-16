#include <cstdio>
#include <ctime>
#include <string>
#include "FileManager.h"

#ifdef _WIN32
	#include <direct.h>
	#define MKDIR(p) _mkdir(p)
#else
	#include <sys/stat.h>
	#define MKDIR(p) mkdir(p, 0755)
#endif

std::string FileManager::createDirectory(const std::string& aditionData, const std::string& baseDir)
{
	std::time_t now = std::time(nullptr);
	std::tm tmNow;
#ifdef _WIN32
	localtime_s(&tmNow, &now);
#else
	localtime_r(&now, &tmNow);
#endif
	char stamp[32];
	std::strftime(stamp, sizeof(stamp), "%Y-%m-%d_%H-%M-%S", &tmNow);

	std::string dir = baseDir + "/" + stamp + aditionData;

	MKDIR(baseDir.c_str());
	MKDIR(dir.c_str());

	return dir;
}

std::string FileManager::makeFileName(const std::string& runDir, int n)
{
	char name[32];
	snprintf(name, sizeof(name), "heat_%04d.png", n);
	return runDir + "/" + name;
}