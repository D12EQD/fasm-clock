; Usage:
;   pr_info "Hello world"
;   pr_info "I am age of %d", 18

include "inc/call.inc"
include "inc/struct.inc"

extrn printf

; @function 在代码段中定义字符串
; 格式串自带换行
macro pr_debug fmt, [args]{
    common
        push_all
        local argc
        argc = 0
    reverse
        match a, args \{
            push a
            argc = argc + 1
        \}
    common
        call @f
        db fmt, 10, 0
    @@:
        pop rdi

        if argc >= 1
            pop rsi
        end if
        if argc >= 2
            pop rdx
        end if
        if argc >= 3
            pop rcx
        end if
        if argc >= 4
            pop r8
        end if
        if argc >= 5
            pop r9
        end if
        if argc >= 6
            err 'pr_debug: too many arguments (max 5)'
        end if

        xor eax, eax
        call printf
        pop_all
}

; pr_cont_debug：同上，但不自动换行
macro pr_cont_debug fmt, [args]{
    common
        push_all
        local argc
        argc = 0
    reverse
        match a, args \{
            push a
            argc = argc + 1
        \}
    common
        call @f
        db fmt, 0
    @@:
        pop rdi

        if argc >= 1
            pop rsi
        end if
        if argc >= 2
            pop rdx
        end if
        if argc >= 3
            pop rcx
        end if
        if argc >= 4
            pop r8
        end if
        if argc >= 5
            pop r9
        end if
        if argc >= 6
            err 'pr_cont_debug: too many arguments (max 5)'
        end if

        xor eax, eax
        call printf
        pop_all
}

; @function
; 默认向 stdout 输出
macro pr_str input_str, input_str_size{
    mov rax, 1
    mov rdi, 1
    mov rsi, input_str 
    mov rdx, input_str_size
    syscall
}
