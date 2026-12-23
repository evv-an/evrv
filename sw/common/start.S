    .section .text.init
    .globl _start
_start:
    la sp, __stack_top
    la t0, __bss_start
    la t1, __bss_end

loop:
    beq t0, t1, done
    sw zero, 0(t0)
    addi t0, t0, 4
    j   loop
done:
    call main
    ecall
1:  j    1b