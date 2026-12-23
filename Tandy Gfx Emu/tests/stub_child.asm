; DOS EXEC fixture: report exact command tail and alter a font vector.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
cpu 8086
bits 16
org 100h
    xor cx,cx
    mov cl,[80h]
    mov bx,1
    mov dx,81h
    mov ah,40h
    int 21h
    mov dx,dummy
    mov ax,251fh
    int 21h
    mov ax,4c07h
    int 21h
dummy db 0
