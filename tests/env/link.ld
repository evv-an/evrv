OUTPUT_ARCH( "riscv" )
ENTRY(_start)

PHDRS
{
  text PT_LOAD FLAGS(5);   /* read + execute */
  data PT_LOAD FLAGS(6);   /* read + write */
}

SECTIONS
{
  . = 0x00000000;
  .text.init : { *(.text.init) } :text
  .text : { *(.text) } :text
  . = ALIGN(16);
  .data : { *(.data) } :data
  .bss : { *(.bss) } :data
  _end = .;
}
