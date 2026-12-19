#include <stdio.h>

int main(void)
{
    __asm__ volatile(
        "li t0, 16\n"
        ".global serial_loop\n"
        "serial_loop:\n"
        "addi t0, t0, -1\n"
        "nop\n"
        "nop\n"
        "csrr a1, mhpmcounter3\n"
        "addi t1, a1, 0\n"
        "bnez t0, serial_loop\n"
        ".global serial_end\n"
        "serial_end:\n"
        :
        :
        : "t0", "t1", "a1", "memory");

    puts("PASS");
    return 0;
}
