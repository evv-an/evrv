SECTIONS
{
    . = 0;
    .text   : { *(.text.init) *(.text .text.*) }
    .rodata : { *(.rodata .rodata.* .srodata .srodata.*) }
    .data   : { *(.data .data.* .sdata .sdata.*) }

    . = ALIGN(4);
    __bss_start = .;
    .bss    : { *(.bss .bss.* .sbss .sbss.*) *(COMMON) }
    . = ALIGN(4);
    __bss_end = .;

    __stack_top = 0x4000;
    ASSERT(__bss_end < __stack_top, "program does not fit in memory")
}