; numeric_inspector.asm
; Assignment 1: data sizes, data transfer and integer arithmetic

default rel                          ; RIP-relative addressing

MULTIPLIER equ 3                     ; constant, takes no memory

section .data
    byte_value    db 0x2A                  ; 1 byte
    word_value    dw 0x1234                ; 2 bytes
    dword_value   dd 0x12345678            ; 4 bytes
    qword_value   dq 0x1122334455667788    ; 8 bytes
    first_number  dq 125
    second_number dq 8
    signed_number dq -37                   ; two's complement

section .bss
    byte_copy        resb 1
    word_copy        resw 1
    dword_copy       resd 1
    qword_copy       resq 1
    first_copy       resq 1
    second_copy      resq 1
    sum_result       resq 1
    diff_result      resq 1
    product_result   resq 1
    quotient_result  resq 1
    remainder_result resq 1
    signed_result    resq 1

section .text
    global main

main:
    mov rbp, rsp                     ; for correct debugging in SASM

    ; load values: memory -> register
    movzx rax, byte [byte_value]     ; zero extension
    movzx rbx, word [word_value]     ; zero extension
    mov ecx, [dword_value]           ; clears upper half of rcx
    mov rdx, [qword_value]
    mov r8, [first_number]
    mov r9, [second_number]

    ; store values: register -> memory
    mov [byte_copy], al
    mov [word_copy], bx
    mov [dword_copy], ecx
    mov [qword_copy], rdx
    mov [first_copy], r8
    mov [second_copy], r9

    ; addition: 125 + 8 = 133
    mov rax, r8
    add rax, r9
    mov [sum_result], rax

    ; subtraction: 125 - 8 = 117
    mov rax, r8
    sub rax, r9
    mov [diff_result], rax

    ; multiplication: 125 * 8 = 1000
    mov rax, r8
    imul rax, r9
    mov [product_result], rax

    ; unsigned division: 125 / 8
    mov rax, r8
    xor rdx, rdx                     ; high half of dividend RDX:RAX = 0
    div r9
    mov [quotient_result], rax       ; 15
    mov [remainder_result], rdx      ; 5

    ; signed addition: -37 + 8 = -29
    mov rax, [signed_number]
    add rax, r9
    mov [signed_result], rax

    xor eax, eax                     ; return 0
    ret
