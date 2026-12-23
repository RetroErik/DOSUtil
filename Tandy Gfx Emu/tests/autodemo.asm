; Test fixture: select Space Quest after 90 seconds, then enqueue F9.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
; The INT 1Ch handler only updates a counter and the BIOS keyboard buffer.
; No DOS calls, conversions, I/O ports, PIT changes or audio in the handler.
cpu 8086
bits 16
org 100h
    jmp start
handler:
    push ax
    push bx
    push dx
    push ds
    cmp word [cs:countdown],0
    je .chain
    dec word [cs:countdown]
    jnz .chain
    mov ax,40h
    mov ds,ax
    mov bx,[1ch]
    mov dx,bx
    add dx,2
    cmp dx,3eh
    jb .nowrap
    mov dx,1eh
.nowrap:
    cmp dx,[1ah]
    je .chain
    cmp byte [cs:stage],0
    jne .run
    mov word [bx],0231h          ; Number 1: select Space Quest.
    inc byte [cs:stage]
    mov word [cs:countdown],55   ; Allow the menu highlight to redraw.
    jmp .queued
.run:
    mov word [bx],4300h          ; F9 make code, no ASCII.
.queued:
    mov [1ch],dx
.chain:
    pop ds
    pop dx
    pop bx
    pop ax
    jmp far [cs:old_vector]
start:
    mov ax,cs
    mov ss,ax
    mov sp,stack_top
    mov ds,ax
    mov es,ax
    mov [params+4],ax
    mov [params+8],ax
    mov [params+12],ax
    mov bx,(program_end-$$+100h+15)/16
    mov ah,4ah
    int 21h
    jc error
    mov ax,351ch
    int 21h
    mov [old_vector],bx
    mov [old_vector+2],es
    mov dx,handler
    mov ax,251ch
    int 21h
    push cs
    pop es
    mov dx,child
    mov bx,params
    mov ax,4b00h
    int 21h
    push cs
    pop ds
    push cs
    pop es
    mov ax,cs
    mov ss,ax
    mov sp,stack_top
    lds dx,[old_vector]
    mov ax,251ch
    int 21h
    mov ax,4c00h
    int 21h
error:
    mov ax,4c01h
    int 21h
old_vector dd 0
countdown dw 1638
stage db 0
params dw 0,tail,0,5ch,0,6ch,0
%ifdef REFERENCE
child db 'SIERRA.COM',0
tail db 3,' -t',13
%else
child db 'TGE.COM',0
tail db 0,13
%endif
times 512 db 0
stack_top:
program_end:
