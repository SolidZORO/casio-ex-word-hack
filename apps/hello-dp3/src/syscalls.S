.text

.macro SYSCALL name, number
.global _\name
.type _\name, @function
_\name:
    mov.l 1f, r0
    mov.l 2f, r1
    mov.l @r1, r1
    jmp @r1
    nop
    nop
    .align 2
1:  .long \number
2:  .long 0x74000000
.endm

SYSCALL sys_0x07, 0x07
SYSCALL sys_0x01, 0x01
SYSCALL sys_printxy, 0x1b
