
    .globl startup
    .globl __start

	.extern main

    .section .text

startup:
__start:

	move.w	#0x2700, sr 			/* disable interrupts */
	move.l	#__stack_end, a0

	cmp.l	#0, a0
	beq    1f
	move.l	a0, sp

1:
	/* Clear BSS */
 	lea.l   __e_bss, a0
 	move.l  a0, d2
 	lea.l   __s_bss, a1
 	sub.l   a1, a0
 	move.l  a0, d0
 	bra   3f
2:	clr.b   (a1)+
3:	sub.l 	#1, d0
	cmp.l 	#-1, d0
	bne   	2b

	lea.l   __e_data, a0
	lea.l   __s_data, a1    /* target in a1 */
	sub.l   a1, a0
	move.l  a0, d0             /* num bytes to copy in d0 */
	lea.l   __data_rom, a2      /* source in a2 */
	bra    5f
4:
	move.b  (a2)+, (a1)+
5:
	sub.l 	#1, d0
	cmp.l 	#-1, d0
	bne   	4b

    clr.l -(sp)                         | **envp is null
    clr.l -(sp)                         | **argv is null
    clr.l -(sp)                         | argc is zero too
    jsr main                            | Call the C code
    lea 12(sp),sp                       | Clean up the stack

.infloop:
    bra .infloop                        | main shouldn't return. loop if it does
