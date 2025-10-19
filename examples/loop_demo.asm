; loop_demo.asm -- simple loop to decrement CX and print '*' each time
bits 16
org 0x100
    mov cx, 5
.loop:
    mov ah, 0x02
    mov dl, '*'
    int 0x21
    loop .loop
    ret