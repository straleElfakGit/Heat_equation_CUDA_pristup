#ifndef FILE_MANAGER_H
#define FILE_MANAGER_H

#include <string>

class FileManager
{
public:
	static std::string createDirectory(const std::string& aditionData = "", const std::string & baseDir = "generated_pictures");
	static std::string makeFileName(const std::string& runDir, int n);
};

#endif // !FILE_MANAGER_H
