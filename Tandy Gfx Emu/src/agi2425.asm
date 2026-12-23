; Replacement for the 512-byte JR_GRAF.OVL in DEMOPAC5, AGI 2.425.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
; https://www.youtube.com/@RetroErik
; Original overlay ABI established from the checksum-pinned original.
; AX = AH:x, AL:y; BX = BH:height, BL:width; DL = fill colour.
; Coordinates are AGI logical pixels, 160 wide. Traversal is upwards.
; AGI stores colour in the low nibble, priority in the high nibble.
cpu 8086
bits 16
org 9350h
    jmp strict near init
    jmp strict near text
    jmp strict near reinit
    jmp strict near shake
    jmp strict near blit
    jmp strict near rows
    jmp strict near fill

init:
    mov ax,0013h
    int 10h
    mov word [1307h],0a000h
    push ds
    push cs
    pop ds
    mov si,rgbi
    xor al,al
    mov dx,3c8h
    out dx,al
    inc dx
    mov cx,48
.dac:
    lodsb
    out dx,al
    loop .dac
    pop ds
    ret
text:
    mov ax,0003h
    int 10h
    ret
reinit:
    push si
    push di
    push bp
    call init
    call 5372h                   ; Original AGI reinitialization helper.
    pop bp
    pop di
    pop si
    ret
shake:
    ; CRTC horizontal-sync displacement has no portable MCGA equivalent.
    ; This version consumes the pending shake delta; effect is unsupported.
    mov word [12fdh],0
    ret
blit:
    mov cx,bx
    call 5477h                   ; Original source offset y*160+x -> DI.
    mov si,di
    mov bx,cx
    call dest
    mov bp,bx
    and bp,00ffh
    add bp,160                   ; Source row rewind including width.
    xor dx,dx
    mov dl,bl
    shl dx,1
    add dx,320                   ; Destination row rewind including width.
    push ds
    push es
    mov es,[1307h]
    mov ds,[1305h]
    cld
.row:
    xor ch,ch
    mov cl,bl
.pixel:
    lodsb
    and al,0fh
    mov ah,al
    stosw                        ; Two host pixels per logical AGI pixel.
    loop .pixel
    dec bh
    jz .done
    sub si,bp
    sub di,dx
    jmp .row
.done:
    pop es
    pop ds
    ret
dest:
    ; Compute y including AGI's vertical picture offset, then x*2.
    push ax
    push bx
    xor bx,bx
    mov bl,al
    add bx,[130fh]
    shl bx,1
    mov di,[bx+1311h]
    xor bx,bx
    mov bl,ah
    shl bx,1
    add di,bx
    pop bx
    pop ax
    ret
fill:
    push ax                      ; Preserve caller coordinates and scratch.
    push es
    mov es,[1307h]
    call dest
    mov al,dl
    and al,0fh
    mov ah,al
    xor dx,dx
    mov dl,bl
    shl dx,1
    add dx,320
    cld
.row:
    xor ch,ch
    mov cl,bl
    rep stosw
    dec bh
    jz .done
    sub di,dx
    jmp .row
.done:
    pop es
    pop ax
    ret
rows:
    push es
    push ds
    pop es
    mov di,1311h
    xor ax,ax
    mov cx,200
    cld
.row:
    stosw
    add ax,320
    loop .row
    pop es
    ret
%include "rgbi.inc"
; Profile patches call this fixed entry for BIOS-style window clearing.
; Mode 13h BIOS scrolling does not reproduce the Tandy background fill.
times 170h-($-$$) db 0
clear_window:
    push ax
    push bx
    push cx
    push dx
    push di
    push es
    push bp
    mov bp,sp
    mov ax,0a000h
    mov es,ax
    xor ax,ax
    mov al,[ss:bp+9]              ; CH: top character row.
    mov dx,2560
    mul dx
    mov di,ax
    xor ax,ax
    mov al,[ss:bp+8]              ; CL: left character column.
    shl ax,1
    shl ax,1
    shl ax,1
    add di,ax
    xor bx,bx
    mov bl,[ss:bp+6]              ; DL: right column.
    sub bl,[ss:bp+8]
    inc bx
    shl bx,1
    shl bx,1
    shl bx,1
    xor dx,dx
    mov dl,[ss:bp+7]              ; DH: bottom row.
    sub dl,[ss:bp+9]
    inc dx
    shl dx,1
    shl dx,1
    shl dx,1
    mov al,[ss:bp+11]             ; BH: background RGBI colour.
    and al,15
    mov ah,al
    cld
.row:
    mov cx,bx
    shr cx,1
    rep stosw
    sub di,bx
    add di,320
    dec dx
    jnz .row
    pop bp
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
; AGI overwrites offsets 1E0h onward as workspace after loading.
times 1e0h-($-$$) db 0
times 512-($-$$) db 0
