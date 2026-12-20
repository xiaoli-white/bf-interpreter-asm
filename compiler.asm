%include "./bc.asm"
section .text
global compile
global bc_buf
compile:
    ; content: rdi
    ; len: rsi
    ; (ret) buf_len: rax (in bc_buf), -1 on error
    push rbp
    mov rbp, rsp
    xor rax, rax                    ; buf_len
    lea rcx, [rel bc_buf]           ; bc_buf
    xor rdx, rdx                    ; index
.main_loop:
    cmp rdx, rsi
    jge .end
    movzx r8, byte [rdi + rdx]      ; curr_char
    inc rdx
    cmp r8, '<'
    jne .L0
    mov byte [rcx + rax], LSHIFT
    inc rax
    jmp .main_loop
.L0:
    cmp r8, '>'
    jne .L1
    mov byte [rcx + rax], RSHIFT
    inc rax
    jmp .main_loop
.L1:
    cmp r8, '+'
    jne .L2
    mov byte [rcx + rax], ADD
    inc rax
    jmp .main_loop
.L2:
    cmp r8, '-'
    jne .L3
    mov byte [rcx + rax], SUB
    inc rax
    jmp .main_loop
.L3:
    cmp r8, '.'
    jne .L4
    mov byte [rcx + rax], PRINT
    inc rax
    jmp .main_loop
.L4:
    cmp r8, ','
    jne .L5
    mov byte [rcx + rax], INPUT
    inc rax
    jmp .main_loop
.L5:
    cmp r8, '['
    jne .L6
    mov byte [rcx + rax], JZ
    push rax
    push rcx
    push rsi
    push rdx
    lea rsi, [rdx - 1]
    mov rdx, [rsp + 8]
    mov rcx, rax
    call _find_matched_right_bracket
    mov r8, rax
    pop rdx
    pop rsi
    pop rcx
    pop rax
    cmp r8, -1
    je .error                   ; unmatched '['
    mov word [rcx + rax + 1], r8w
    add rax, 3
    jmp .main_loop
.L6:
    cmp r8, ']'
    jne .main_loop
    mov byte [rcx + rax], JNZ
    push rax
    push rcx
    push rsi
    push rdx
    lea rsi, [rdx - 1]
    mov rdx, rax
    call _find_matched_left_bracket
    mov r8, rax
    pop rdx
    pop rsi
    pop rcx
    pop rax
    cmp r8, -1
    je .error                   ; unmatched ']'
    mov word [rcx + rax + 1], r8w
    add rax, 3
    jmp .main_loop
.end:
    pop rbp
    ret
.error:
    mov rax, -1
    pop rbp
    ret
_find_matched_left_bracket:
    ; rdi: content
    ; rsi: curr_index
    ; rdx: start_off
    ; (ret) matched_offset: rax (-1 on fail)
    mov rax, rdx
    xor rcx, rcx                ; right_bracket_count
    dec rsi
.fmlb_loop:
    cmp rsi, 0
    jl .fmlb_fail
    movzx edx, byte [rdi + rsi] ; curr_char
    cmp edx, '['
    je .fmlb_open
    cmp edx, ']'
    je .fmlb_close
    cmp edx, '<'
    je .fmlb_dec1
    cmp edx, '>'
    je .fmlb_dec1
    cmp edx, '+'
    je .fmlb_dec1
    cmp edx, '-'
    je .fmlb_dec1
    cmp edx, '.'
    je .fmlb_dec1
    cmp edx, ','
    je .fmlb_dec1
    jmp .fmlb_next
.fmlb_close:
    sub rax, 3
    inc rcx
    jmp .fmlb_next
.fmlb_open:
    sub rax, 3
    test rcx, rcx
    jz .fmlb_matched
    dec rcx
    jmp .fmlb_next
.fmlb_dec1:
    dec rax
.fmlb_next:
    dec rsi
    jmp .fmlb_loop
.fmlb_matched:
    ret
.fmlb_fail:
    mov rax, -1
    ret
_find_matched_right_bracket:
    ; rdi: content
    ; rsi: curr_index
    ; rdx: len
    ; rcx: start_off
    ; (ret) matched_offset: rax (-1 on fail)
    mov rax, rcx
    xor rcx, rcx                ; left_bracket_count
    add rax, 3
    inc rsi
.fmrb_loop:
    cmp rsi, rdx
    jae .fmrb_fail
    movzx r8, byte [rdi + rsi]  ; curr_char
    cmp r8, ']'
    je .fmrb_close
    cmp r8, '['
    je .fmrb_open
    cmp r8, '<'
    je .fmrb_inc1
    cmp r8, '>'
    je .fmrb_inc1
    cmp r8, '+'
    je .fmrb_inc1
    cmp r8, '-'
    je .fmrb_inc1
    cmp r8, '.'
    je .fmrb_inc1
    cmp r8, ','
    je .fmrb_inc1
    jmp .fmrb_next
.fmrb_open:
    inc rcx
    add rax, 3
    jmp .fmrb_next
.fmrb_close:
    test rcx, rcx
    jz .fmrb_matched
    dec rcx
    add rax, 3
    jmp .fmrb_next
.fmrb_inc1:
    inc rax
.fmrb_next:
    inc rsi
    jmp .fmrb_loop
.fmrb_matched:
    ret
.fmrb_fail:
    mov rax, -1
    ret

section .bss
bc_buf resb 4 << 20 ; 4 MiB
