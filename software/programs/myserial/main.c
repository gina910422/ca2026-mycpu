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
#if defined(MYCPU) && !defined(MYCPU_NO_ZICSR)
        "csrr a1, mhpmcounter3\n"
#else
        "addi a1, zero, 0\n"
#endif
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
