#include <iostream>
#include "floorcfg.hpp"

int main()
{
	std::ifstream cfgfile("/etc/shell.cfg");
	if (!cfgfile)
	{
		std::cerr << "Failed to open /etc/shell.cfg" << std::endl;
		std::perror("\tifstream");
		return EXIT_FAILURE;
	}

	FloorCfg::Config config;
	if (!config.LoadFile(cfgfile, std::cerr))
		return EXIT_FAILURE;

	return EXIT_SUCCESS;
}
