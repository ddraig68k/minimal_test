#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "duart.h"

#define VERSION_NUMBER "0.1"
uint32_t testval = 0xDEADBEEF;
uint8_t v2 = 0x42;

int main(void)
{
    char string[16];
	char buffer[16];

    mc68681_init();

	print_string("\n");
    print_string("Y Ddraig 68010 bootloader version ");
    print_string(VERSION_NUMBER);
    print_string("\n");

    print_string("Testing printing number\n");
	print_string(itoa(testval, buffer, 16));
	print_string("\n");
	string[8] = 0;
	for (int i = 0; i < 8; i++)
	{
		uint8_t n = (testval >> ((7 - i) * 4)) & 0x0F;
		if (n < 10)
			string[i] = '0' + n;
		else
			string[i] = 'A' + (n - 10);
	}
	print_string(string);
	print_string("\n");

    print_string("Testing done\n");

    while (1)
    {
    }

	return 0;
}