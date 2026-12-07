sys_read            equ 0
sys_write           equ 1
sys_open            equ 2
sys_close           equ 3
sys_stat            equ 4
sys_fstat           equ 5
sys_lstat           equ 6
sys_poll            equ 7
sys_lseek           equ 8
sys_mmap            equ 9
sys_mprotect        equ 10
sys_munmap          equ 11
sys_brk             equ 12
sys_ioctl           equ 16
sys_gettime         equ 228
sys_nanosleep       equ 230
sys_exit            equ 60

stdin  equ 0
stdout equ 1
stderr equ 2

EINTR equ 4 ; Interrupted system call

CLOCK_MONOTONIC equ 1

; @macro syscall function
; 默认不保存寄存器，调用者根据自己的选择进行保护
macro scall number, [args] {
    common
        local sc_var_pos
        sc_var_pos = 0
        mov rax, number
    forward
        if sc_var_pos = 0
            if ~ args eq rdi
                mov rdi, args
            end if
        else if sc_var_pos = 1
            if ~ args eq rsi
                mov rsi, args
            end if
        else if sc_var_pos = 2
            if ~ args eq rdx
                mov rdx, args
            end if
        else if sc_var_pos = 3
            if ~ args eq r10
                mov r10, args
            end if
        else if sc_var_pos = 4
            if ~ args eq r8
                mov r8, args
            end if
        else if sc_var_pos = 5
            if ~ args eq r9
                mov r9, args
            end if
        end if
        sc_var_pos = sc_var_pos + 1
    common
        syscall
}

; 调用 Linux C 函数（System V x86 ABI）
; 寄存器顺序 rdi rsi rdx rcx r8 r9
macro fcall function, [args] {
    common
        local c_var_pos
        c_var_pos = 0
    forward
        if c_var_pos = 0
            if ~ (args eq rdi)
                mov rdi, args
            end if
        else if c_var_pos = 1
            if ~ (args eq rsi)
                mov rsi, args
            end if
        else if c_var_pos = 2
            if ~ (args eq rdx)
                mov rdx, args
            end if
        else if c_var_pos = 3
            if ~ (args eq rcx)
                mov rcx, args
            end if
        else if c_var_pos = 4
            if ~ (args eq r8)
                mov r8, args
            end if
        else if c_var_pos = 5
            if ~ (args eq r9)
                mov r9, args
            end if
        else
            err 'ccall: more than 6 arguments'
        end if
        c_var_pos = c_var_pos + 1
    common
        call function
}

