section .text
global strlen, print_str, print_int, read_file, exit
strlen:
    ; str: rdi
    ; (ret) len: rax
    xor rax, rax
.loop:
    cmp byte [rdi + rax], 0
    je .end
    inc rax
    jmp .loop
.end:
    ret
print_str:
    ; str: rdi
    push rbp
    mov rbp, rsp
    call strlen
    mov rsi, rdi
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    syscall
    pop rbp
    ret
print_int:
    ; integer: rdi
    mov  rax, rdi
    sub  rsp, 32
    lea  rsi, [rsp + 31]
    mov  byte [rsi], 0
    mov  r8,  1
    test rax, rax
    jns  .positive
    neg  rax
    mov  r8, -1
.positive:
    mov  rcx, 10
.convert:
    xor  rdx, rdx
    div  rcx
    add  dl, '0'
    dec  rsi
    mov  [rsi], dl
    test rax, rax
    jnz  .convert
    cmp  r8, 0
    jg   .print
    dec  rsi
    mov  byte [rsi], '-'
.print:
    lea  rdx, [rsp + 31]
    sub  rdx, rsi
    mov  rax, 1
    mov  rdi, 1
    syscall
    add  rsp, 32
    ret
exit:
    ; status: rdi
    mov rax, 60
    syscall

read_file:
    ; path: rdi
    ; buf: rsi
    ; max_len: rdx
    ; (ret) bytes_read: rax (>=0), -1 on error
    push rbx
    push r12
    push r13
    push r14
    mov r12, rsi                ; buf
    mov r13, rdx                ; max_len
    xor r14, r14                ; total

    mov rax, 2                  ; SYS_open
    xor esi, esi                ; O_RDONLY
    xor edx, edx                ; mode
    syscall
    test rax, rax
    js .rf_error
    mov rbx, rax                ; fd

.rf_loop:
    cmp r14, r13
    jge .rf_done
    xor eax, eax                ; SYS_read
    mov rdi, rbx
    lea rsi, [r12 + r14]
    mov rdx, r13
    sub rdx, r14
    syscall
    test rax, rax
    js .rf_read_error
    jz .rf_done                 ; EOF
    add r14, rax
    jmp .rf_loop

.rf_read_error:
    mov r14, -1
.rf_done:
    mov rax, 3                  ; SYS_close
    mov rdi, rbx
    syscall
    mov rax, r14
    jmp .rf_ret

.rf_error:
    mov rax, -1
.rf_ret:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
