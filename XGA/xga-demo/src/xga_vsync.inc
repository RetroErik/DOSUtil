; Vertical retrace source and display start units for real XGA hardware
; (HW_FIX builds).
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
;
; A real XGA in an extended graphics mode does not decode the VGA ports, so
; Input Status 1 (3DAh) cannot report its retrace. IBM's XGA Toolkit writes 1
; to Interrupt Status (21x5) bit 0 and waits until the XGA sets the bit again
; at the start of vertical blanking. 86Box returns the value last written to
; 21x5, but drives 3DAh bit 3 from the XGA scanout. detect_vsync therefore
; tries the XGA latch, then 3DAh, then gives up. PIT channel 0 bounds every
; wait, so a silent source cannot stall a frame or hang with interrupts off.
;
; IBM documents the Display Pixel Map Offset (index 40h-42h) in 8-byte units,
; and XFree86's AGX/XGA server writes it that way for XGA. 86Box scans it in
; 4-byte units. A start written in 4-byte units therefore shows VRAM at twice
; the intended address on a real XGA. detect_vsync picks the unit from the
; retrace source: only the 86Box-style 3DAh fallback selects 4-byte units.

VSYNC_NONE equ 0
VSYNC_XGA equ 1
VSYNC_VGA equ 2
VSYNC_WRAPS equ 4               ; PIT counter wraps: 82-110 ms in mode 3

; Call once after set_xga_mode.
detect_vsync:
    push ax
    push cx
    push dx
    mov dx, [io_base]
    add dx, 5
    mov cx, 2                   ; blanking may begin between OUT and IN once
.clear_test:
    mov al, 1
    out dx, al                  ; writing 1 clears the start-of-blanking bit
    in al, dx
    test al, 1
    jz .try_xga
    loop .clear_test
    jmp .try_vga                ; still set: a stored value, not a latch
.try_xga:
    mov byte [vsync_source], VSYNC_XGA
    call wait_retrace
    jnc .done
.try_vga:
    mov byte [vsync_source], VSYNC_VGA
    call wait_retrace
    jc .no_source
    mov byte [start_shift], 2   ; 86Box: display start in 4-byte units
    jmp .done
.no_source:
    mov byte [vsync_source], VSYNC_NONE
.done:
    pop dx
    pop cx
    pop ax
    ret

; EAX = VRAM byte offset of the first displayed pixel, a multiple of 8.
; Index 42h is written last; 86Box applies the new start on that write.
write_display_start:
    push eax
    push ebx
    push cx
    push dx
    mov cl, [start_shift]
    shr eax, cl
    mov ebx, eax
    mov dx, [io_base]
    add dx, 0x0a
    mov ah, bl
    mov al, 0x40
    out dx, ax
    mov ah, bh
    mov al, 0x41
    out dx, ax
    shr ebx, 16
    mov ah, bl
    mov al, 0x42
    out dx, ax
    pop dx
    pop cx
    pop ebx
    pop eax
    ret

; Wait for the start of the next vertical blanking interval. Returns CF=1 at
; once without a source. A source that stays silent for VSYNC_WRAPS PIT wraps
; is dropped, so a lost retrace costs one timeout instead of one per frame.
wait_retrace:
    push ax
    push bx
    push cx
    push dx
    push si
    mov dx, [io_base]
    add dx, 5
    mov bx, 0x0101              ; BL = status bit 0; BH = wait until it is set
    cmp byte [vsync_source], VSYNC_XGA
    jne .vga
    mov al, bl
    out dx, al                  ; clear the latch, then wait for the next edge
    jmp .start
.vga:
    cmp byte [vsync_source], VSYNC_VGA
    jne .fail
    mov dx, 0x3da
    mov bx, 0x0008              ; bit 3; BH = 0 first waits for retrace to end
.start:
    mov cl, VSYNC_WRAPS
    call vsync_read_pit
    mov si, ax
.poll:
    in al, dx
    and al, bl
    cmp al, bh
    je .edge
    call vsync_read_pit
    cmp ax, si
    mov si, ax
    jbe .poll                   ; the PIT counts down; a larger count wrapped
    dec cl
    jnz .poll
    mov byte [vsync_source], VSYNC_NONE
.fail:
    stc
    jmp .done
.edge:
    cmp bh, bl
    mov bh, bl                  ; 3DAh: now wait for the next retrace to begin
    jne .poll
    clc
.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; AX = PIT channel 0 count.
vsync_read_pit:
    xor al, al
    out 0x43, al                ; latch channel 0 without changing its mode
    in al, 0x40
    mov ah, al
    in al, 0x40
    xchg al, ah
    ret

; Print the retrace source and start units once the text mode is restored.
report_vsync:
    push ax
    push bx
    push dx
    movzx bx, byte [vsync_source]
    shl bx, 1
    mov dx, [vsync_messages+bx]
    mov ah, 9
    int 0x21
    mov dx, msg_start_8
    cmp byte [start_shift], 3
    je .units
    mov dx, msg_start_4
.units:
    mov ah, 9
    int 0x21
    pop dx
    pop bx
    pop ax
    ret

vsync_source db VSYNC_NONE
start_shift db 3                ; 3 = IBM XGA 8-byte units, 2 = 86Box
vsync_messages dw msg_vsync_none, msg_vsync_xga, msg_vsync_vga
msg_vsync_none db 'Vsync source: none found, frames are not synchronized', 13, 10, '$'
msg_vsync_xga db 'Vsync source: XGA Interrupt Status register (21x5)', 13, 10, '$'
msg_vsync_vga db 'Vsync source: VGA Input Status port (3DAh)', 13, 10, '$'
msg_start_8 db 'Display start units: 8 bytes (IBM XGA)', 13, 10, '$'
msg_start_4 db 'Display start units: 4 bytes (86Box)', 13, 10, '$'
