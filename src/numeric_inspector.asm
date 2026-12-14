default rel
section .data

section .bss

section .text
global main

main:
    mov rbp, rsp
    xor rax, rax
    ret
