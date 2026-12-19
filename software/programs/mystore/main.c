#include <stdio.h>

static unsigned data;

int main(void)
{
    __asm__ volatile(
        "li t0, 16\n"
        "li t1, 88\n"
        "mv t2, %0\n"
        ".global ram_loop\n"
        "ram_loop:\n"
        "sw t1, 0(t2)\n"
        "addi t0, t0, -1\n"
        "nop\n"
        "nop\n"
        "bnez t0, ram_loop\n"
        ".global ram_end\n"
        "ram_end:\n"
        "li t0, 16\n"
        "li t2, 0x10001004\n"
        ".global device_loop\n"
        "device_loop:\n"
        "sw t1, 0(t2)\n"
        "addi t0, t0, -1\n"
        "nop\n"
        "nop\n"
        "bnez t0, device_loop\n"
        ".global device_end\n"
        "device_end:\n"
        :
        : "r"(&data)
        : "t0", "t1", "t2", "memory");

    puts("\nPASS");
    return 0;
}
