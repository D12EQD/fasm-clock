; 实用小功能

macro push_reg [reg] {
    forward
    push reg
}

macro pop_reg [reg] {
    reverse
    pop reg
}

; 保护所有 System and Function 调用者寄存器
macro push_all{
    push_reg rax, rbx, rcx, rdx, rdi, rsi, r8, r9, r10, r11, r12, r13, r14, r15
}
macro pop_all{
    pop_reg rax, rbx, rcx, rdx, rdi, rsi, r8, r9, r10, r11, r12, r13, r14, r15
}
