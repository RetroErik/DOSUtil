; XGAPRIM - show IBM XGA display status, or select the XGA card or the
; onboard VGA as the active VGA display.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
; https://www.youtube.com/@RetroErik
;
;   XGAPRIM      Read-only status report
;   XGAPRIM X    Select the XGA card's VGA display path
;   XGAPRIM V    Return to the onboard VGA (XGA op mode 04h, as at boot)
;   XGAPRIM /Q   With X or V: no message on success
;   XGAPRIM /?   Help
;
; Errorlevel: 0 = OK, 1 = no XGA found, 2 = unknown option.
;
; Assembled with -DSYS this becomes XGAPRIM.SYS, a CONFIG.SYS device driver
; that takes the same options, for example DEVICE=XGAPRIM.SYS X /Q.
; It performs the action once during initialization and keeps only its
; small device header resident.

    cpu 8086

%ifdef SYS
    org 0

    dd -1                          ; last driver in this file
    dw 0x8000                      ; character device
    dw strategy
    dw interrupt
    db 'XGAPRIM$'

request dd 0

strategy:
    mov [cs:request], bx
    mov [cs:request + 2], es
    retf

interrupt:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push ds
    push es
    les bx, [cs:request]
    cmp byte [es:bx + 2], 0
    je .init
    mov word [es:bx + 3], 0x8103   ; error, done, unknown command
    jmp .out
.init:
    call init
    les bx, [cs:request]
    mov word [es:bx + 3], 0x0100   ; done
    mov word [es:bx + 0x0e], resident_end
    mov [es:bx + 0x10], cs
.out:
    pop es
    pop ds
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    retf

resident_end:

; Everything below is released after initialization.

init:
    mov [cs:old_ss], ss
    mov [cs:old_sp], sp
    mov ax, cs
    cli
    mov ss, ax
    mov sp, init_stack_top
    sti
    cld
    ; Copy the CONFIG.SYS line (after DEVICE=) into this segment.
    lds si, [es:bx + 0x12]
    mov es, ax
    mov di, cmd_buf
    mov cx, cmd_buf_len - 1
.copy:
    lodsb
    cmp al, 13
    je .copied
    cmp al, 10
    je .copied
    or al, al
    jz .copied
    stosb
    loop .copy
.copied:
    xor al, al
    stosb
    push cs
    pop ds
    ; Skip the driver's own file name.
    mov si, cmd_buf
.lead:
    lodsb
    cmp al, ' '
    je .lead
    cmp al, 9
    je .lead
.name:
    cmp al, ' '
    je .args
    cmp al, 9
    je .args
    or al, al
    jz .args
    lodsb
    jmp .name
.args:
    dec si
    call run_main
    cli
    mov ss, [cs:old_ss]
    mov sp, [cs:old_sp]
    sti
    ret

run_main:
    mov [init_sp], sp
    jmp main

; AL = errorlevel. Unwinds to the driver's initialization routine.
quit:
    mov sp, [init_sp]
    ret

%else
    org 0x100

start:
    mov si, 0x81
    jmp main

; AL = errorlevel.
quit:
    mov ah, 0x4c
    int 0x21
%endif

; ---------------------------------------------------------------------------
; DS:SI = option string ending in CR, LF, or NUL.

main:
    cld
.next:
    lodsb
    cmp al, ' '
    je .next
    cmp al, 9
    je .next
    cmp al, 13
    je .done
    cmp al, 10
    je .done
    or al, al
    jz .done
    cmp al, '/'
    je .switch
    cmp al, '-'
    jne .letter
.switch:
    lodsb
.letter:
    cmp al, '?'
    je help
    or al, 0x20
    cmp al, 'x'
    je .x
    cmp al, 'v'
    je .v
    cmp al, 't'
    je .t
    cmp al, 'q'
    jne bad_option
    mov byte [quiet], 1
    jmp .next
.x:
    mov byte [action], 1
    jmp .next
.v:
    mov byte [action], 2
    jmp .next
.t:
    mov byte [action], 3
    jmp .next
.done:
    mov al, [action]
    cmp al, 1
    je takeover
    cmp al, 2
    je onboard
    cmp al, 3
    je decode_test
    jmp status

bad_option:
    mov dx, msg_help
    call print
    mov al, 2
    jmp quit

help:
    mov dx, msg_help
    call print
    mov al, 0
    jmp quit

; ---------------------------------------------------------------------------
; Status report. Only reads registers. POS setup mode is entered briefly to
; read the adapter IDs, exactly as the demos and Reference Disk do.

status:
    mov ah, 0x0f
    int 0x10
    mov [old_mode], al
    in al, 0x94
    mov [port94], al
    mov dx, 0x3c3
    in al, dx
    mov [port3c3], al
    call detect_xga
    pushf

    mov dx, msg_title
    call print

    mov dx, msg_mode
    call print
    mov al, [old_mode]
    call print_hex8_h

    mov dx, msg_94
    call print
    mov al, [port94]
    call print_hex8_h

    mov dx, msg_3c3
    call print
    mov al, [port3c3]
    call print_hex8_h

    mov dx, msg_vga
    call print
    cmp byte [pos_ok], 0
    jne .vga_known
    mov dx, msg_no_pos
    call print
    jmp .xga
.vga_known:
    mov dx, msg_id
    call print
    mov ax, [vga_id]
    call print_hex16
    mov dx, msg_h_pos102
    call print
    mov al, [vga_pos102]
    call print_hex8
    mov dx, msg_enabled
    test byte [vga_pos102], 1
    jnz .vga_state
    mov dx, msg_disabled
.vga_state:
    call print

.xga:
    mov dx, msg_xga
    call print
    popf
    jnc .xga_found
    mov dx, msg_not_found
    call print
    mov al, 1
    jmp quit

.xga_found:
    mov dx, msg_slot
    call print
    mov dl, [xga_slot]
    add dl, '0'
    mov ah, 2
    int 0x21
    mov dx, msg_xga1
    cmp word [card_id], 0x8fdb
    je .type
    mov dx, msg_xga2
.type:
    call print
    mov ax, [card_id]
    call print_hex16
    mov dx, msg_close
    call print

    mov dx, msg_pos
    call print
    ; Use fixed offsets so the POS report cannot run beyond the four bytes.
    mov al, [pos]
    call print_hex8_sep
    mov al, [pos + 1]
    call print_hex8_sep
    mov al, [pos + 2]
    call print_hex8_sep
    mov al, [pos + 3]
    call print_hex8_h

    mov dx, msg_io
    call print
    mov ax, [io_base]
    call print_hex16
    mov dx, msg_h_crlf
    call print

    mov dx, msg_opmode
    call print
    mov dx, [io_base]
    in al, dx
    mov [op_mode], al
    call print_hex8
    mov dx, msg_h_space
    call print
    mov bl, [op_mode]
    and bx, 7
    shl bx, 1
    mov dx, [op_text + bx]
    call print

    mov dx, msg_active
    call print
    mov dx, msg_act_xga
    mov al, [op_mode]
    and al, 5
    cmp al, 1                      ; modes 1 and 3: XGA VGA path decodes
    je .active
    mov dx, msg_act_vga
.active:
    call print

    mov dx, msg_aperture
    call print
    mov dx, [io_base]
    inc dx
    in al, dx
    call print_hex8_h

    mov al, 0
    jmp quit

; ---------------------------------------------------------------------------
; Takeover. Resets the XGA to VGA operation with address decoding enabled,
; the same sequence the demos and the NT XGA driver use on exit.

takeover:
    call prepare_switch
    mov al, 1                      ; operating mode: VGA, decode enabled
    mov dx, msg_done
    jmp finish_switch

; ---------------------------------------------------------------------------
; Return to the onboard VGA. The 55 SX boots with the XGA in operating mode
; 04h (extended graphics), where its VGA path does not answer. Blank the XGA
; output, put the card back in that mode, and reinitialize the onboard VGA.

onboard:
    call prepare_switch
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0064
    out dx, ax                     ; XGA palette mask 0: blank the XGA output
    mov al, 4                      ; operating mode: extended graphics
    mov dx, msg_onboard
    jmp finish_switch

; Save the BIOS mode, find the XGA, and reset its extended registers.
; Exits with errorlevel 1 if no XGA is present.
prepare_switch:
    mov ah, 0x0f
    int 0x10
    mov [old_mode], al
    call detect_xga
    jnc .found
    mov dx, msg_no_xga
    call print
    mov al, 1
    jmp quit
.found:
    mov dx, [io_base]
    inc dx
    xor al, al
    out dx, al                     ; aperture control off
    add dx, 3
    out dx, al                     ; interrupt enable off
    inc dx
    mov al, 0xff
    out dx, al                     ; clear interrupt status
    mov dx, [io_base]
    add dx, 0x0a
    mov si, reset_table
    mov cx, reset_count
.reset:
    lodsw
    out dx, ax
    loop .reset
    ret

; AL = XGA operating mode, DX = message. Then enable whichever VGA now
; decodes the VGA ports and restore the BIOS text mode.
finish_switch:
    push dx
    mov dx, [io_base]
    out dx, al
    mov dx, 0x3c3
    mov al, 1
    out dx, al
    mov ax, 0x1202
    mov bl, 0x30
    int 0x10
    xor ah, ah
    mov al, [old_mode]
    and al, 0x7f
    int 0x10
    pop dx
    cmp byte [quiet], 0
    jne .silent
    call print
.silent:
    mov al, 0
    jmp quit

; ---------------------------------------------------------------------------
; Decode test. Probes the VGA ports and text memory in the current XGA
; operating mode, then with the XGA's VGA path off (modes 00h and 04h), and
; restores the mode. Whatever answers while the XGA is off is the onboard VGA.

decode_test:
    mov ah, 0x0f
    int 0x10
    mov [old_mode], al
    call detect_xga
    jnc .found
    mov dx, msg_no_xga
    call print
    mov al, 1
    jmp quit
.found:
    mov dx, [io_base]
    in al, dx
    mov [op_mode], al
    cli
    call probe
    mov [res_cur], bl
    mov dx, [io_base]
    xor al, al
    out dx, al
    call probe
    mov [res_m0], bl
    mov dx, [io_base]
    mov al, 4
    out dx, al
    call probe
    mov [res_m4], bl
    mov dx, [io_base]
    mov al, [op_mode]
    out dx, al
    sti

    mov dx, msg_t_title
    call print
    mov dx, msg_t_cur
    call print
    mov al, [op_mode]
    call print_hex8
    mov dx, msg_t_cur2
    call print
    mov bl, [res_cur]
    call print_probe
    mov dx, msg_t_m0
    call print
    mov bl, [res_m0]
    call print_probe
    mov dx, msg_t_m4
    call print
    mov bl, [res_m4]
    call print_probe
    mov dx, msg_t_note
    call print
    mov al, 0
    jmp quit

; Returns BL bit 0 = VGA ports answer, bit 1 = text memory answers.
probe:
    xor bl, bl
    mov dx, 0x3ce
    mov ax, 0x0a00                 ; GC index 0 (set/reset) = 0Ah
    out dx, ax
    inc dx
    in al, dx
    and al, 0x0f
    cmp al, 0x0a
    jne .ports_done
    dec dx
    mov ax, 0x0500
    out dx, ax
    inc dx
    in al, dx
    and al, 0x0f
    cmp al, 0x05
    jne .ports_done
    or bl, 1
.ports_done:
    mov dx, 0x3ce
    xor ax, ax                     ; set/reset back to the BIOS default 0
    out dx, ax

    push es
    mov ax, 0xb800
    cmp byte [old_mode], 7
    jne .seg
    mov ax, 0xb000
.seg:
    mov es, ax
    mov di, 0x7ffe                 ; end of the 32 KB text window, off-screen
    mov cx, [es:di]
    mov word [es:di], 0x55aa
    cmp word [es:di], 0x55aa
    jne .mem_done
    mov word [es:di], 0xaa55
    cmp word [es:di], 0xaa55
    jne .mem_done
    or bl, 2
.mem_done:
    mov [es:di], cx
    pop es
    ret

print_probe:
    mov dx, msg_t_ports
    call print
    mov dx, msg_t_yes
    test bl, 1
    jnz .ports
    mov dx, msg_t_no
.ports:
    call print
    mov dx, msg_t_mem
    call print
    mov dx, msg_t_yes_nl
    test bl, 2
    jnz .mem
    mov dx, msg_t_no_nl
.mem:
    jmp print

; ---------------------------------------------------------------------------
; Scan POS slots 0-9 for an XGA-1 (8FDBh) or XGA-2 (8FDAh).
; Slot 0 is the system-board video. CF set if no XGA was found.

detect_xga:
    mov ax, 0xc400
    int 0x15
    jc .fail
    mov [pos_base], dx
    mov byte [pos_ok], 1
    xor cx, cx
.slot:
    mov word [card_id], 0xffff
    push cx
    cli
    or cx, cx
    jnz .select_slot
    mov al, 0xdf
    out 0x94, al
    jmp .read_pos
.select_slot:
    mov bx, cx
    mov ax, 0xc401
    int 0x15
    jc .deselect
.read_pos:
    mov dx, [pos_base]
    in ax, dx
    mov [card_id], ax
    add dx, 2
    mov di, pos
    mov bx, 4
.read_byte:
    in al, dx
    mov [di], al
    inc di
    inc dx
    dec bx
    jnz .read_byte
.deselect:
    pop cx
    or cx, cx
    jnz .normal_slot
    mov al, 0xff
    out 0x94, al
    mov ax, [card_id]
    mov [vga_id], ax
    mov al, [pos]
    mov [vga_pos102], al
    jmp .compare
.normal_slot:
    push cx
    mov bx, cx
    mov ax, 0xc402
    int 0x15
    pop cx
.compare:
    sti
    cmp word [card_id], 0x8fdb
    je .found
    cmp word [card_id], 0x8fda
    je .found
    inc cx
    cmp cx, 9
    jbe .slot
.fail:
    stc
    ret
.found:
    mov [xga_slot], cl
    ; io = 0x2100 + ((POS 102h & 0x0e) << 3)
    mov al, [pos]
    and al, 0x0e
    xor ah, ah
    mov cl, 3
    shl ax, cl
    add ax, 0x2100
    mov [io_base], ax
    clc
    ret

; ---------------------------------------------------------------------------

print:
    mov ah, 9
    int 0x21
    ret

print_hex16:
    push ax
    mov al, ah
    call print_hex8
    pop ax
print_hex8:
    push cx
    push ax
    mov cl, 4
    shr al, cl
    call print_nibble
    pop ax
    call print_nibble
    pop cx
    ret

print_nibble:
    push ax
    and al, 0x0f
    add al, '0'
    cmp al, '9'
    jbe .out
    add al, 7
.out:
    mov dl, al
    mov ah, 2
    int 0x21
    pop ax
    ret

print_hex8_h:
    call print_hex8
    mov dx, msg_h_crlf
    jmp print

print_hex8_sep:
    call print_hex8
    mov dx, msg_h_sep
    jmp print

; ---------------------------------------------------------------------------

reset_table:
    dw 0x0036                      ; sprite off
    dw 0xff64
    dw 0x1550
    dw 0x1450
    dw 0x0051
    dw 0x0454
    dw 0x7f70
    dw 0x202a
reset_count equ ($ - reset_table) / 2

op_text:
    dw op0, op1, op2, op3, op4, op5, op5, op5

op0 db 'VGA, decode disabled', 13, 10, '$'
op1 db 'VGA, decode enabled', 13, 10, '$'
op2 db '132-column text, decode disabled', 13, 10, '$'
op3 db '132-column text, decode enabled', 13, 10, '$'
op4 db 'Extended graphics', 13, 10, '$'
op5 db 'Reserved', 13, 10, '$'

msg_help:
    db 'XGAPRIM - IBM XGA display status and selector', 13, 10
    db 'By Dag Erik Hages', 0x91, 'ter / Retro Erik using Codex in VS Code', 13, 10
    db 13, 10
    db '  XGAPRIM      Show display status (read only)', 13, 10
    db '  XGAPRIM X    Make the XGA card the active VGA display', 13, 10
    db '  XGAPRIM V    Return to the onboard VGA display', 13, 10
    db '  XGAPRIM T    Test which VGA answers with the XGA path off', 13, 10
    db '  XGAPRIM /Q   With X or V: no message on success', 13, 10
    db '  XGAPRIM /?   Show this help', 13, 10
    db 13, 10
    db 'CONFIG.SYS: DEVICE=XGAPRIM.SYS X /Q', 13, 10
    db 'Errorlevel: 0 = OK, 1 = no XGA found, 2 = unknown option', 13, 10, '$'

msg_title    db 'XGAPRIM status (read only)', 13, 10, '$'
msg_mode     db 'BIOS video mode  : $'
msg_94       db 'Port 94h         : $'
msg_3c3      db 'Port 3C3h        : $'
msg_vga      db 'Onboard VGA      : $'
msg_no_pos   db 'POS not available', 13, 10, '$'
msg_id       db 'ID $'
msg_h_pos102 db 'h, POS 102h $'
msg_enabled  db 'h (enabled)', 13, 10, '$'
msg_disabled db 'h (disabled)', 13, 10, '$'
msg_xga      db 'XGA adapter      : $'
msg_not_found db 'not found', 13, 10, '$'
msg_slot     db 'slot $'
msg_xga1     db ', XGA-1 (ID $'
msg_xga2     db ', XGA-2 (ID $'
msg_close    db 'h)', 13, 10, '$'
msg_pos      db 'XGA POS 102-105h : $'
msg_io       db 'XGA I/O base     : $'
msg_opmode   db 'XGA op mode      : $'
msg_aperture db 'XGA aperture ctl : $'
msg_active   db 'Active display   : $'
msg_act_xga  db 'XGA card (VGA path)', 13, 10, '$'
msg_act_vga  db 'Onboard VGA', 13, 10, '$'
msg_h_sep    db 'h $'
msg_h_space  db 'h  $'
msg_h_crlf   db 'h', 13, 10, '$'
msg_no_xga   db 'No IBM XGA adapter found.', 13, 10, '$'
msg_done     db 'XGA selected as the active VGA display.', 13, 10, '$'
msg_onboard  db 'Onboard VGA selected as the active display.', 13, 10, '$'

msg_t_title  db 'XGAPRIM VGA decode test', 13, 10, '$'
msg_t_cur    db 'Current mode $'
msg_t_cur2   db 'h: $'
msg_t_m0     db 'XGA mode 00h:     $'
msg_t_m4     db 'XGA mode 04h:     $'
msg_t_ports  db 'ports $'
msg_t_mem    db ', memory $'
msg_t_yes    db 'yes$'
msg_t_no     db 'no$'
msg_t_yes_nl db 'yes', 13, 10, '$'
msg_t_no_nl  db 'no', 13, 10, '$'
msg_t_note   db 'In modes 00h and 04h the XGA VGA path is off;', 13, 10
             db '"yes" there means the onboard VGA still decodes.', 13, 10, '$'

res_cur    db 0
res_m0     db 0
res_m4     db 0
pos_ok     db 0
action     db 0
quiet      db 0
old_mode   db 0
port94     db 0
port3c3    db 0
xga_slot   db 0
op_mode    db 0
vga_pos102 db 0
vga_id     dw 0
card_id    dw 0
pos_base   dw 0
io_base    dw 0
pos        times 4 db 0

%ifdef SYS
cmd_buf_len equ 128
old_ss     dw 0
old_sp     dw 0
init_sp    dw 0
cmd_buf    times cmd_buf_len db 0
    align 2
init_stack times 512 db 0
init_stack_top:
%endif
