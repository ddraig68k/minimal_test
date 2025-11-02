#include "string.h"
#include "duart.h"
#include "ctype.h"

void reverse(char *str, int length)
{
    int start = 0;
    int end = length - 1;
    while (start < end)
    {
        char temp = str[start];
        str[start] = str[end];
        str[end] = temp;
        end--;
        start++;
    }
}

void print_string(const char *str)
{
    while (*str != 0)
    {
        char ch = *str++;
        serial_put(ch);
    }
}

int strlen(const char *str)
{
	const char *ss = str;
	while (*ss)
		ss++;
	return ss - str;
}

char* itoa(int num, char* str, int base)
{
    int i = 0;
    int negative = 0;

    // Handle when number is 0
    if (num == 0)
    {
        str[i++] = '0';
        str[i] = '\0';
        return str;
    }

    if (num < 0 && base == 10)
    {
        negative = 1;
        num = -num;
    }

    // Process digits in reverse
    while (num != 0)
    {
        int rem = num % base;
        str[i++] = (rem > 9) ? (rem - 10) + 'A' : rem + '0';
        num = num / base;
    }

    // Add '-' if negative
    if (negative)
        str[i++] = '-';

    str[i] = '\0'; // terminate string

    // Reverse string
    reverse(str, i);

    return str;
}
