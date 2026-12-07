; sk 表示在栈上

struc string [ __str ]{
    common
    . db __str, 0
    .size = $ - . - 1
}

struc WinSize {
    .row    dw ?
    .col    dw ?
    .xpixel dw ?
    .ypixel dw ?
}

struc timespec{
    .sec  dq ?
    .nsec dq ?
}


macro sk_timespec reg, sec, nsec{
    common
    sub rsp, 16
    if ~sec eq NULL
        mov qword [rsp], sec
        ; display "sk_timespec define sec", 10
    end if

    if ~nsec eq NULL
        mov qword [rsp + 8], nsec
        ; display "sk_timespec define nsec", 10
    end if
    mov reg, rsp
}
