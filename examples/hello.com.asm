; hello.com.asm  -- simple DOS .COM example, prints string using INT 21h function 09h
bits 16
org 0x100
    mov dx, msg
    mov ah, 0x09
    int 0x21
    ret
msg db 'Hello 8086 from COM$'