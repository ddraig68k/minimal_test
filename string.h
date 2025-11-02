#ifndef _STRING_H_
#define _STRING_H_

void print_string(const char *str);
void print_hex(unsigned int val, int digits);


int strlen(const char *str);
char* itoa(int num, char* str, int base);
unsigned int hex_to_int(const char *str);
int strcmp(const char *s1, const char *s2);
int strcasecmp(const char *s1, const char *s2);

#endif
