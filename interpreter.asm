%include "./bc.asm"
section .text
global interpreter_main
interpreter_main:
    ; bc_buf: rdi
    ; bc_buf_len: rsi
    push rbp
    mov rbp, rsp
    xor rax, rax            ; pc
    xor rdx, rdx            ; ptr
    lea r8, [rel vm_mem]
.main_loop:
    cmp rax, rsi
    jge .end
    mov cl, byte [rdi+rax]  ; curr_code
    inc rax
    cmp cl, LSHIFT
    je .L1
    cmp cl, RSHIFT
    je .L2
    cmp cl, ADD
    je .L3
    cmp cl, SUB
    je .L4
    cmp cl, PRINT
    je .L5
    cmp cl, INPUT
    je .L6
    cmp cl, JZ
    je .L7
    cmp cl, JNZ
    je .L8
    jmp .main_loop
.L1:
    dec rdx
    jmp .main_loop
.L2:
    inc rdx
    jmp .main_loop
.L3:
    inc byte [r8+rdx]
    jmp .main_loop
.L4:
    dec byte [r8+rdx]
    jmp .main_loop
.L5:
    push rax
    push rdi
    push rsi
    push rdx
    mov rax, 1
    mov rdi, 1
    lea rsi, [r8+rdx]
    mov rdx, 1
    syscall
    pop rdx
    pop rsi
    pop rdi
    pop rax
    jmp .main_loop
.L6:
    push rax
    push rdi
    push rsi
    push rdx
    xor rax, rax
    xor rdi, rdi
    lea rsi, [r8+rdx]
    mov rdx, 1
    syscall
    pop rdx
    pop rsi
    pop rdi
    pop rax
    jmp .main_loop
.L7:
    cmp byte [r8+rdx], 0
    jne .L7_skip
    movzx rax, word [rdi+rax]
    jmp .main_loop
.L7_skip:
    add rax, 2
    jmp .main_loop
.L8:
    cmp byte [r8+rdx], 0
    je .L8_skip
    movzx rax, word [rdi+rax]
    jmp .main_loop
.L8_skip:
    add rax, 2
    jmp .main_loop
.end:
    pop rbp
    ret

section .bss
vm_mem resb 30000
