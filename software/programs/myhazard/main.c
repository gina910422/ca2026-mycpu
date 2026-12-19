#include <stdio.h>

static unsigned data[2];

int main(void)
{
    __asm__ volatile(
        "li t0, 16\n"
        "li t1, 7\n"
        "mv t2, %0\n"
        ".global hazard_loop\n"
        "hazard_loop:\n"
        "addi t0, t0, -1\n"
        "mul a1, t1, t1\n"
        "sw a1, 4(t2)\n"
        "nop\n"
        "nop\n"
        "bnez t0, hazard_loop\n"
        ".global hazard_end\n"
        "hazard_end:\n"
        :
        : "r"(data)
        : "t0", "t1", "t2", "a1", "memory");

    puts(data[1] == 49 ? "PASS" : "FAIL");
    return data[1] != 49;
}
