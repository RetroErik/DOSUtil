; Emit video mode and five IVT entries for before/after DOS integration checks.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
cpu 8086
bits 16
org 100h
    mov ah,0fh
    int 10h
    mov [state],al
    push cs
    pop es
    xor ax,ax
    mov ds,ax
    mov di,state+1
    mov si,10h*4
    movsw
    movsw
    mov si,8*4
    movsw
    movsw
    mov si,1ch*4
    movsw
    movsw
    mov si,1fh*4
    movsw
    movsw
    mov si,43h*4
    movsw
    movsw
    push cs
    pop ds
    mov bx,1
    mov dx,state
    mov cx,21
    mov ah,40h
    int 21h
    mov ax,4c00h
    int 21h
state times 21 db 0
