; 默认以0结尾，size不包括0
struc string [ __str ]{
    common
    . db __str, 0
    .size = $ - . - 1
}

struc WinSize {
    align 16
    .row    dw 0
    .col    dw 0
    .xpixel dw 0
    .ypixel dw 0
}
