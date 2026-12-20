section .text
extern read_file, print_str, exit, compile, interpreter_main, bc_buf
global _start

_start:
    mov r8, [rsp]
    lea r9, [rsp + 8]

    cmp r8, 2
    jl print_help

    mov rdi, [r9 + 8]           ; argv[1]
    lea rsi, [rel src_buf]
    mov rdx, src_buf_size
    call read_file
    test rax, rax
    js read_error

    lea rdi, [rel src_buf]
    mov rsi, rax
    call compile
    test rax, rax
    js compile_error
    mov rsi, rax                ; bc_buf_len

    lea rdi, [rel bc_buf]
    call interpreter_main

    xor rdi, rdi
    call exit

read_error:
    lea rdi, [rel read_err_msg]
    call print_str
    mov rdi, 1
    call exit

compile_error:
    lea rdi, [rel compile_err_msg]
    call print_str
    mov rdi, 1
    call exit

print_help:
    mov rax, 1
    mov rdi, 1
    lea rsi, [rel usage_msg]
    mov rdx, usage_msg_len
    syscall
    xor rdi, rdi
    call exit

section .rodata
usage_msg: db `Usage: bf <filepath>\n`
usage_msg_len: equ $ - usage_msg
read_err_msg: db `Error: cannot read file\n`, 0
compile_err_msg: db `Error: unmatched bracket\n`, 0
src_buf_size: equ 1 << 20

section .bss
src_buf resb 1 << 20
