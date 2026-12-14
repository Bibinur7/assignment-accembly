default rel
; Part A
section .data
    byte_value db 0x2A
    word_value dw 0x1234
    dword_value dd 0x12345678
    qword_value dq 0x1122334455667788
    first_number dq 125
    second_number dq 8
    signed_number dq -37
    MULTIPLIER equ 3

section .bss
    saved_byte resq 1
    saved_word resq 1
    saved_dword resq 1
    saved_qword resq 1
    saved_first resq 1
    saved_second resq 1

section .text
global main

main:
    mov rbp, rsp

    ; Part B
    movzx rax, byte [byte_value]
    movzx rbx, word [word_value]
    mov ecx, dword [dword_value]
    mov rdx, qword [qword_value]
    mov r8, qword [first_number]
    mov r9, qword [second_number]

    mov qword [saved_byte], rax
    mov qword [saved_word], rbx
    mov qword [saved_dword], rcx
    mov qword [saved_qword], rdx
    mov qword [saved_first], r8
    mov qword [saved_second], r9

    xor rax, rax
    ret
