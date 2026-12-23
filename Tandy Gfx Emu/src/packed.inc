; Foreground conversion of a Tandy packed screen into linear mode 13h.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
; DS:SI = selected source page (must have 32K/16K contiguous address space).
; ES:0 = output (64,000 bytes); BP = 9 (320 wide) or 8 (160 doubled).
; Preserves all general registers. Does not access video or sound registers.
; Uses CS data below; caller must serialize calls. No interrupt installation.
packed_convert:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov [cs:packed_base],si
    xor di,di
    xor dx,dx
    cld
.row:
    push dx
    mov ax,dx
    mov bx,dx
    cmp bp,8
    je .small_offset
    and bx,3
    shr ax,1
    shr ax,1
    mov cx,160
    jmp .offset
.small_offset:
    and bx,1
    shr ax,1
    mov cx,80
.offset:
    mul cx
    mov si,ax
    mov cl,13
    shl bx,cl
    add si,bx
    add si,[cs:packed_base]
    mov cx,160
    cmp bp,8
    jne .wide
    mov cx,80
.small:
    lodsb
    mov bl,al
    and bl,15
    shr al,1
    shr al,1
    shr al,1
    shr al,1
    mov ah,al
    stosw
    mov al,bl
    mov ah,al
    stosw
    loop .small
    jmp .next
.wide:
    lodsb
    mov ah,al
    and ah,15
    shr al,1
    shr al,1
    shr al,1
    shr al,1
    stosw
    loop .wide
.next:
    pop dx
    inc dx
    cmp dx,200
    jb .row
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
packed_base dw 0
