; Synthetic packed-format self-test and full-frame baseline benchmark.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
cpu 8086
bits 16
org 100h
    jmp start
%include "packed.inc"
start:
    mov ax,0f00h
    int 10h
    mov [oldmode],al
    mov ax,1a00h
    xor bx,bx
    int 10h
    cmp al,1ah
    jne badhost
    cmp bl,7
    jb badhost
    cmp bl,0ch
    ja badhost
    cmp bl,9
    je badhost
    mov [dcc],bl
    mov ax,0013h
    int 10h
    mov dx,3c8h
    xor al,al
    out dx,al
    inc dx
    mov si,rgbi
    mov cx,48
.palette:
    lodsb
    out dx,al
    loop .palette
    mov ax,0a000h
    mov es,ax
    mov di,source
    xor ax,ax
    mov cx,32768
.pattern:
    mov [di],al
    inc al
    inc di
    loop .pattern
    mov si,source
    mov bp,9
    call packed_convert
    cmp byte [80h],0
    jne .bench
    xor ah,ah
    int 16h                      ; Inspect 320x200 source, then press a key.
.bench:
    call clock
    mov [tick_start],dx
    mov word [frames],32
.wide:
    call packed_convert
    dec word [frames]
    jnz .wide
    call clock
    sub dx,[tick_start]
    mov [ticks9],dx
    mov bp,8
    call packed_convert
    cmp byte [80h],0
    jne .small_bench
    xor ah,ah
    int 16h                      ; Inspect 160x200 source doubled, then press a key.
.small_bench:
    call clock
    mov [tick_start],dx
    mov word [frames],32
.small:
    call packed_convert
    dec word [frames]
    jnz .small
    call clock
    sub dx,[tick_start]
    mov [ticks8],dx
    xor ah,ah
    mov al,[oldmode]
    int 10h
    push cs
    pop ds
    mov dx,title
    call print
    xor ax,ax
    mov al,[dcc]
    call decimal
    mov dx,wide_msg
    call print
    mov ax,[ticks9]
    call decimal
    mov dx,small_msg
    call print
    mov ax,[ticks8]
    call decimal
    mov dx,tail_msg
    call print
    mov ax,4c00h
    int 21h
badhost:
    mov dx,host_msg
    call print
    mov ax,4c01h
    int 21h
clock:
    push cx
    push si
    push bp
    xor ah,ah
    int 1ah
    pop bp
    pop si
    pop cx
    ret
decimal:
    xor cx,cx
    mov bx,10
.divide:
    xor dx,dx
    div bx
    push dx
    inc cx
    or ax,ax
    jnz .divide
.digit:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop .digit
    ret
print:
    mov ah,09h
    int 21h
    ret
oldmode db 3
dcc db 0
frames dw 0
tick_start dw 0
ticks9 dw 0
ticks8 dw 0
title db 'TGE synthetic benchmark: 32 full frames, BIOS ticks (18.2065/s).',13,10
      db 'By Dag Erik Hages',91h,'ter / Retro Erik using Codex in VS Code',13,10
      db 'Host display combination code (decimal): $'
wide_msg db 13,10,'320x200 packed, 4 banks: $'
small_msg db 13,10,'160x200 packed, 2 banks, doubled: $'
tail_msg db 13,10,'No retrace waits. Interrupts enabled. No PIT changes.',13,10
         db 'ticks * 54.9254 / 32 = milliseconds per full frame.',13,10
         db 'Avoid running across midnight. This is not AGI dirty-rectangle cost.',13,10,'$'
host_msg db 'ERROR: VGA/MCGA BIOS not detected.',13,10,'$'
%include "rgbi.inc"
source times 32768 db 0
