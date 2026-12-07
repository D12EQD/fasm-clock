format ELF64

include "inc/call.inc"
include "inc/print.inc"
include "inc/struct.inc"
include "inc/utils.inc"

; =================== bss data section ===================
section '.bss' align 8

; ANSI escape sequences
ANSI_CLS           string 0x1B, '[2J'
ANSI_CURSOR_HOME   string 0x1B, '[H'

align 8
global_time timespec

align 8
g_win WinSize

; =================== code section ===================
section '.text' executable align 8

; @function
; 对输入的字符串进行数字转换
; args: 
;   rdi 字符串数组地址
; return : 
;   rax 转换成的数字
; used:
;   rax, rbx, rdi
get_number_from_string:
    xor rax, rax 
.loop:
    movzx rbx, byte [rdi]
    ; break
    cmp rbx, 0
    je .break

    cmp rbx, '0'
    jl .failed

    cmp rbx, '9'
    jg .failed

    sub rbx, '0'
    imul rax, 10
    inc rdi
    add rax, rbx

    jmp .loop
.break:
    ret
.failed:
    mov rax, -1
    ret


; @function 
; 将时钟数字转为三个时钟数字
; args : 
;   rdi 需要转换的数字
; return :
;   If successful, rcx : rax : rdi = hour : minute : second
;   When error occurs, the function returns rax as an error. If rax = -1, it indicates a system error.
;   If rax equal -2, it means that the input number is so big that the number of hour will greater than 99
div_number_to_clock_number:
    xor rdx, rdx
    mov rax, rdi

    mov rcx, 60
    idiv rcx

    mov rdi, rdx ; remainder

    ; mov rax, rdx ; quotient
    xor rdx, rdx
    idiv rcx

    mov rcx, rax
    mov rax, rdx

    ; pr_debug "tranfrom the number to %ld:%ld:%ld", rcx, rax, rdi

    cmp rcx, 99
    jg .failed
    ret
.failed:
    ; pr_debug "div number failed"
    mov rax, -1
    ret

; @function 
; 根据数组的输入参数字符串，作为时间处理
; args : 
;   rdi 为系统参数数量 
;   rsi 为系统参数栈地址
; return:
;   rax 作为结果，单位为second
; used:
;   rdi, rsi, rbx, rax, rcx, rdx, r8
clock_get_number_from_args:
    xor rcx, rcx ; 计数器
    xor rdx, rdx ; 结果
    mov r8, rdi
    
    test r8, r8
    jz .failed
    .loop:
        mov rdi, qword [rsi + rcx * 8]
        call get_number_from_string

        cmp rax, -1
        je .failed

        imul rdx, 60
        add rdx, rax

        inc rcx
        dec r8
        jnz .loop

    mov r15, rdx
    pr_debug "The clock seconds is %ld", r15
    mov rax, rdx
    ret

.failed:
    mov rax, -1
    ret


; @function
; args : rdi, 
;   the number of clock down
; returns :
;   0 success -1 fail
clock_start:
    mov r12, rdi ; r12暂存
    test r12, r12
    jz .failed

    scall sys_gettime, CLOCK_MONOTONIC, global_time
    cmp rax, -1
    je .failed

.loop: 
    ; clean screen
    pr_str ANSI_CLS, ANSI_CLS.size
    fcall div_number_to_clock_number, r12
    cmp rax, -1
    je .failed

    pr_debug "%02ld:%02ld:%02ld", rcx, rax, rdi

    add qword [global_time.sec], 1
    fcall clock_sleep_one_second, global_time
    cmp rax, -1
    je .failed

    dec r12
    jz .success
    jmp .loop

.success:
    pr_str ANSI_CLS, ANSI_CLS.size
    pr_debug "The countdown is over", 0
    ret
.failed:
    pr_debug "The countdown is error", 0
    ret



; @function
; 每0.05秒询问一次时钟，直到时间大于等于 rdi 指向的时间信息
; args :
;   rdi struct timespec
; return :
;   rax 0 success, -1 failed
clock_sleep_one_second:
    ; enter function
    push_reg rbp, r12, r13, r14, r15
    mov rbp, rsp
    mov r15, rdi ; input struct timespec

    sk_timespec r12, NULL, NULL
    sk_timespec r13, 0, 50000000
    sk_timespec r14, NULL, NULL

    ; pr_debug "r12 = %lx, r13 = %lx, r14 = %lx, r15 = %lx", r12, r13, r14, r15

@@:
    scall sys_nanosleep, CLOCK_MONOTONIC, 0, r13, r14
    cmp rax, EINTR
    jne .next

    mov rax, [r14]
    mov qword [r13], rax

    mov rax, [r14 + 8]
    mov qword [r13 + 8], rax

    jmp @b

.next:
    test rax, rax
    jnz .failed ; err

    scall sys_gettime, CLOCK_MONOTONIC, r12
    test rax, rax   ; err
    mov rax, -1
    jnz .failed

    mov rax, [r15]
    mov rbx, [r12]
    cmp rbx, rax
    jl @b

    mov rax, [r15 + 8]
    mov rbx, [r12 + 8]
    cmp rbx, rax
    jl @b

.success:
    mov rax, 0
    mov rsp, rbp
    pop_reg rbp, r12, r13, r14, r15
    ret
.failed:
    mov rax, -1
    mov rsp, rbp
    pop_reg rbp, r12, r13, r14, r15
    ret

; @ entry
public _start
_start:
    scall sys_ioctl, stdout, 0x5413, g_win
    cmp rax, -1
    je .g_win_init_failed

    shr word [g_win.row], 1
    shr word [g_win.col], 1

    ; args processing
    mov rdi, [rsp]
    cmp rdi, 1
    je .arg_count_error
    cmp rdi, 4
    jg .arg_count_error

    lea rsi, [rsp + 16]
    sub rdi, 1

    ; input args
    fcall clock_get_number_from_args, rdi, rsi
    cmp rax, -1
    je .clock_get_number_from_args_error

    ; clock start, rdi = rax, which is the returned value of clock_get_number_from_args
    fcall clock_start, rax

    ; exit 0
    scall sys_exit, 0

.arg_count_error:
    pr_debug "The number of input parameters should be between 1 and 3", 0
    scall sys_exit, 1

.clock_get_number_from_args_error:
    pr_debug "The input parematers are not numbers", 0
    scall sys_exit, 1

.g_win_init_failed:
    pr_debug "g_win init error"
    scall sys_exit, 1
