// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 3
    add     a0, t0, a0

    slli    t0, a0, 7
    slli    t1, a0, 2
    add     a0, a0, t0
    add     a0, a0, t1

    add     a0, a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)

    slli    t1, a0, 7
    slli    t2, a0, 1
    add     a0, t1, t2

    add     a0, t0, a0
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)

    slli    t1, a0, 7
    slli    t2, a0, 1
    add     a0, t1, t2
    add     a0, t0, a0

    slli    t1, a1, 7
    slli    t2, a1, 1
    add     a1, t1, t2
    add     a1, t0, a1

    li      t0, 32
quiz_state_copy_loop:
    lw      t1, 0(a1)
    sw      t1, 0(a0)
    addi    a0, a0, 4
    addi    a1, a1, 4
    addi    t0, t0, -1
    bne     t0, x0, quiz_state_copy_loop
    lh      t1, 0(a1)
    sh      t1, 0(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    li      t0, 0

    slt     t1, a1, x0
    beq     t1, x0, quiz_mul16_loop
    sub     a1, x0, a1
quiz_mul16_loop:
    beq     a1, x0, quiz_mul16_finish
    andi    t2, a1, 1

    beq     t2, x0, quiz_mul16_loop_next
    add     t0, t0, a0
quiz_mul16_loop_next:
    slli    a0, a0, 1
    srli    a1, a1, 1

    j       quiz_mul16_loop
quiz_mul16_finish:
    beq     t1, x0, quiz_mul16_positive
    sub     t0, x0, t0
quiz_mul16_positive:
    mv      a0, t0
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi    sp, sp, -32
    sw      ra, 0(sp)
    sw      s0, 4(sp)
    sw      s1, 8(sp)
    sw      s2, 12(sp)
    sw      s3, 16(sp)
    sw      s4, 20(sp)

    mv      s0, a0              # u
    mv      s1, a1              # p
    lh      s2, 48(s1)          # B2
    slli    s2, s2, 12          # acc = B2 * 4096
    li      s3, 0               # j = 0

quiz_net_loop:
    slli    t3, s3, 1
    add     t3, s1, t3
    lh      a0, 0(t3)

    mv      a1, s0
    jal     ra, quiz_mul16
    srai    t0, a0, 12

    slli    t3, s3, 1
    add     t3, s1, t3
    lh      t1, 16(t3)
    add     t0, t0, t1

    li      t5, 16384
    add     t0, t0, t5

    blt     t0, x0, quiz_net_clamp_low
    li      t5, 32767
    blt     t5, t0, quiz_net_clamp_high
    j       quiz_net_clamp_done

quiz_net_clamp_low:
    li      t0, 0
    j       quiz_net_clamp_done

quiz_net_clamp_high:
    li      t0, 32767

quiz_net_clamp_done:
    srli    t1, t0, 10
    andi    t2, t0, 1023

    slli    t3, t1, 1
    add     t3, s1, t3
    addi    t3, t3, 50

    lh      s4, 0(t3)           # TAB[i]
    lh      t4, 2(t3)           # TAB[i+1]

    sub     a0, t4, s4
    mv      a1, t2
    jal     ra, quiz_mul16

    srai    a0, a0, 10
    add     a0, a0, s4

    mv      a1, a0

    slli    t3, s3, 1
    add     t3, s1, t3
    lh      a0, 32(t3)

    jal     ra, quiz_mul16
    add     s2, s2, a0

    addi    s3, s3, 1
    li      t5, 8
    blt     s3, t5, quiz_net_loop

quiz_net_finish:
    srai    a0, s2, 12

    lw      ra, 0(sp)
    lw      s0, 4(sp)
    lw      s1, 8(sp)
    lw      s2, 12(sp)
    lw      s3, 16(sp)
    lw      s4, 20(sp)
    addi    sp, sp, 32

    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beq     a0, x0, quiz_dfs_finish

    addi    sp, sp, -16
    sw      ra, 0(sp)
    sw      s0, 4(sp)
    xor     s0, a0, a1

    addi    a0, a0, -1
    jal     quiz_dfs

    add     a0, a0, s0

    lw      s0, 4(sp)
    lw      ra, 0(sp)
    addi    sp, sp, 16

    ret
quiz_dfs_finish:
    mv      a0, a1
    ret

    .size quiz_dfs, .-quiz_dfs
