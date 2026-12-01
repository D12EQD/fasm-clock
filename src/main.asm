format ELF64

include "inc/call.inc"
include "inc/print.inc"
include "inc/struct.inc"

; =================== macro ===================

; =================== data section ===================
section ".data" align 16
win WinSize

cls_str         string 0x1B, '[2J'
cursor_home_str string 0x1B, '[H'
cursor_show_str string 0x1B, '[?25h'

; =================== code section ===================
section '.text' executable align 16

; @function
; 初始化 win
win_init:
    scall sys_ioctl, stdout, 0x5413, win
    ret

; @function
main:
    movzx r12, word [win.col]
    movzx r13, word [win.row]

    ; 获取屏幕宽度一半存放到r13, r12中
    shr r12, 1
    shr r13, 1

    printf "some message", 0
    printf "%s", cls_str

    printf "r12 = %d, r13 = %d", r12, r13
    printf <0x1B, '[%d;%dH'>, r12, r13

    printf "%s", cursor_show_str
    printf "fuck you", 0

@@:
    jmp @b
    ret


public _start
_start:
    call win_init
    call main
    scall sys_exit, 69

