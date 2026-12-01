include "inc/call.inc"

extrn printf

; 输出字符串，fmt 应该为 struct string，拥有字符类型
; 尽量不要使用任何的寄存器
macro printf fmt, [args]{
    common

    call @f
    db fmt, 10, 0
    @@: 
        pop rdi

    xor eax, eax
    fcall printf, rdi, args
}
