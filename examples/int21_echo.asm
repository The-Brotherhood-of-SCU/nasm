; int21_echo.asm -- read char and echo (INT 21h)
bits 16
org 0x100
start:
    mov ah, 0x01  ; DOS read char
    int 0x21
    mov ah, 0x02  ; DOS write char
    mov dl, al
    int 0x21
    ret