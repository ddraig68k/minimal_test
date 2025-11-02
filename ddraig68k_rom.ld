OUTPUT_ARCH(m68k)
SEARCH_DIR(.)

MEMORY
{
    RAM (rwx) : ORIGIN = 0x00002000, LENGTH = 512K-0x2000
    ROM (rx) : ORIGIN = 0x00f80000, LENGTH = 512K
}

stack_size = 0x8000;    /* 32K stack */

_ram_start = ORIGIN(RAM);
_ram_end = ORIGIN(RAM) + LENGTH(RAM);

_stack_start = _ram_end - stack_size;
__stack_end = _ram_end;

SECTIONS
{
	.text :
	{
	    LONG (__stack_end) 	/* System Stack Pointer */
	    LONG (__start)		    /* Program start code */

        . = ALIGN(0x4);
		__s_text = . ;
        *(.text)                /* .text sections (code) */
        *(.text*)               /* .text* sections (code) */
		CONSTRUCTORS

        *(.rodata .rodata.*)

        . = ALIGN(0x4);
        *(.gcc_except_table)

        . = ALIGN(0x4);
        *(.eh_frame)

        KEEP (*(.init))
        KEEP (*(.fini))

		__e_text = . ;
		__data_rom = . ;

	} > ROM

    .data : AT(__data_rom)
    {
        . = ALIGN(0x4);
		__s_data = . ; /* Symbols, to know where to */
        *(.got.plt) *(.got)
        *(.shdata)
        *(.data .data.*)
		__e_data = . ; /* copy the data.            */
        . = ALIGN(0x4);
    } > RAM

    .bss :
	{
        . = ALIGN(0x4);
		__s_bss = . ; /* We should be able */
		*(.bss)
		*(COMMON)
        . = ALIGN(0x4);
		__e_bss = . ; /* to clear the bss. */
	} > RAM

    /DISCARD/ :
	{
		*(.comment)
		*(.note*)
	}
}
