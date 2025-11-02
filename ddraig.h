#ifndef DDRAIG_H
#define DDRAIG_H

#include "hardware_defs.h"

#define ISR_VECT_EXP1(vec)      (*((long *)0x64) = (long)vec)
#define ISR_VECT_IDE(vec)       (*((long *)0x68) = (long)vec)
#define ISR_VECT_PIT(vec)       (*((long *)0x6C) = (long)vec)
#define ISR_VECT_DUART(vec)     (*((long *)0x70) = (long)vec)
#define ISR_VECT_PS2(vec)       (*((long *)0x74) = (long)vec)
#define ISR_VECT_EXP2(vec)      (*((long *)0x78) = (long)vec)
#define ISR_VECT_EXP3(vec)      (*((long *)0x7C) = (long)vec)


#define EXPID_IDENTREG          0xFE
#define EXPID_REG(id, reg)      (*((volatile uint8_t *) (id + reg)))

#define DISABLE_INTERRUPTS()    __asm__ volatile("or.w	#0x0700, %sr");
#define ENABLE_INTERRUPTS()		__asm__ volatile("and.w	#0xF8FF, %sr");


#endif
