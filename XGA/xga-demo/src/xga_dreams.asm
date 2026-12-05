; Dreams XGA v2 development baseline - IBM PS/2 MCA XGA-1.
; Functionally identical to the verified v1 binaries until v2 changes begin.
; Build: python tools/prepare_dreams.py, then NASM with PAN_STYLE 1/0/2.
; TEST_MODE=1/2 retain the original gradient and small BitBLT diagnostics.
; APERTURE_FIX drops the 1 MB/4 MB aperture requirement; SIMULATE_NO_APERTURE
; hides both apertures for 86Box tests. HW_FIX takes the retrace from the XGA
; Interrupt Status register, which real hardware latches (xga_vsync.inc),
; starts with vsync on, adds V as the vsync key, polls the coprocessor
; busy bit less often, loads DREAMS.DAT in large blocks with a
; table-driven inflate and writes the XGAPAN display start in the units the
; adapter uses (8 bytes on IBM XGA, 4 in 86Box).
; Register/mode sources: XGAKIT.ASM, MINI/XGA.INC, NT xgaregs.h/xga.h.

cpu 386
bits 16
org 0x100

%ifndef TEST_MODE
%define TEST_MODE 3
%endif
%ifndef PAN_STYLE
%define PAN_STYLE 1                 ; 1 = scanout, 0 = BitBLT, 2 = CPU copy
%endif

SCREEN_W equ 640
SCREEN_H equ 480
SOURCE_W equ 960
SOURCE_H equ 640
SOURCE_BASE equ SCREEN_W * SCREEN_H       ; 0x4b000
SOURCE_PAGES equ SOURCE_W * SOURCE_H / 4096
PAN_MAX_X equ SOURCE_W - SCREEN_W
PAN_MAX_Y equ SOURCE_H - SCREEN_H
BLT_OP equ 0xA8218000                    ; source map B -> dest A, SRC_COPY
CP_POLL_PAUSE equ 100                    ; HW_FIX turns between busy-bit reads
%if TEST_MODE = 3
%include "dreams_asset.inc"
PROGRESS_BASE equ 236 * SCREEN_W + 168 - 2 * 65536
%ifdef HW_FIX
IMAGE_READ_BUF equ image_page + 8192    ; after the 4 KB inflate output
IMAGE_READ_BYTES equ 24576 - 16         ; slack for the bit look-ahead
%endif
%else
PROGRESS_COLOR equ 255
%endif

start:
    push cs
    pop ds
    mov ah, 0x0f
    int 0x10
    mov [old_mode], al
    mov dx, log_boot_name
    call touch_file
    mov dx, msg_start
    call puts
    call detect_xga
    jc .no_xga
    mov dx, log_detect_name
    call touch_file
%ifndef APERTURE_FIX                ; CPU access uses only the 64 KB window
    cmp dword [aperture], 0
    je .no_aperture
%endif
    call set_xga_mode
    mov byte [mode_active], 1
    mov dx, log_mode_name
    call touch_file
%ifdef HW_FIX
%if PAN_STYLE != 2
    call detect_vsync
%endif
%endif
%if TEST_MODE != 1 && TEST_MODE != 3
    call probe_vram
    jc .no_vram
%endif
    call set_palette
%if TEST_MODE = 1
    call fill_screen
    jmp .wait_key
%else
%if TEST_MODE = 3
    call check_image_cache
    jnc .image_ready
    call probe_vram
    jc .no_vram
    call progress_init
    call open_image
    jc .image_error
    call load_image
    jc .image_error
    call mark_image_cache
.image_ready:
%else
    call fill_source
%endif
    call setup_maps
%if TEST_MODE = 2
    mov word [es:0x60], 127
    mov word [es:0x62], 127
    mov word [es:0x70], 80
    mov word [es:0x72], 80
    mov word [es:0x78], 256
    mov word [es:0x7a], 176
    mov dword [es:0x7c], BLT_OP
    call wait_cp
    jc .cp_timeout
    jmp .wait_key
%else
    mov word [es:0x60], SCREEN_W-1
    mov word [es:0x62], SCREEN_H-1
%if PAN_STYLE = 2
    call cpu_blit
%else
    call full_blit
    jc .cp_timeout
    call log_first_blit
%endif
%if PAN_STYLE = 1
    call configure_scanout
%endif
    call setup_sprite_hud
.frame:
%if PAN_STYLE = 0
    call wait_cp
    jc .cp_timeout
    cmp byte [vsync_enabled], 0
    je .copy_now
    call wait_vsync
    jnc .copy_now
    mov byte [vsync_enabled], 0    ; status bit did not toggle
    mov word [hud_last_fps], 0xffff
    call update_sprite_hud
.copy_now:
    mov ax, [pan_x]
    mov [es:0x70], ax
    mov ax, [pan_y]
    mov [es:0x72], ax
    mov word [es:0x78], 0
    mov word [es:0x7a], 0
    mov dword [es:0x7c], BLT_OP
    call wait_cp
    jc .cp_timeout
    call update_fps
    call update_sprite_hud
%elif PAN_STYLE = 2
    call cpu_blit
    call update_fps
    call update_sprite_hud
%else
    cmp byte [vsync_enabled], 0
    je .set_now
    call wait_vsync
    jnc .set_now
    mov byte [vsync_enabled], 0
    mov word [hud_last_fps], 0xffff
    call update_sprite_hud
.set_now:
    call set_view
    call update_fps
    call update_sprite_hud
    call refresh_source_pages
%endif
    mov ah, 1
    int 0x16
    jz .animate
    xor ah, ah
    int 0x16
    cmp al, 27
    je .wait_key
%if PAN_STYLE != 2
%ifdef HW_FIX
    cmp al, 'v'                    ; V as in the other demos; S still works
    je .toggle_sync
    cmp al, 'V'
    je .toggle_sync
%endif
    cmp al, 's'
    je .toggle_sync
    cmp al, 'S'
    jne .animate
.toggle_sync:
    xor byte [vsync_enabled], 1
    mov byte [fps_started], 0
    mov word [hud_frames], 0
    mov word [hud_fps10], 0
    mov word [hud_last_fps], 0xffff
    call update_sprite_hud
%endif
.animate:
    mov ax, [pan_x]
    add ax, [step_x]
    cmp ax, PAN_MAX_X
    jbe .x_ok
    neg word [step_x]
    add ax, [step_x]
    add ax, [step_x]
.x_ok:
    mov [pan_x], ax
    mov ax, [pan_y]
    add ax, [step_y]
    cmp ax, PAN_MAX_Y
    jbe .y_ok
    neg word [step_y]
    add ax, [step_y]
    add ax, [step_y]
.y_ok:
    mov [pan_y], ax
    jmp .frame
%endif
%endif
.wait_key:
%if TEST_MODE != 3
    xor ah, ah
    int 0x16
    cmp al, 27
    jne .wait_key
%endif
    call restore_mode
%ifdef HW_FIX
%if PAN_STYLE != 2
    call report_vsync
%endif
%endif
    mov ax, 0x4c00
    int 0x21
.cp_timeout:
    call restore_mode
    mov dx, log_cp_error
    call touch_file
    mov dx, msg_cp_timeout
    jmp .error
.no_vram:
    call restore_mode
    mov dx, log_vram_error
    call touch_file
    mov dx, msg_no_vram
    jmp .error
.image_error:
    call restore_mode
    mov dx, msg_image_error
    jmp .error
.no_aperture:
    mov dx, log_ap_error
    call touch_file
    mov dx, msg_no_aperture
    jmp .error
.no_xga:
    mov dx, log_xga_error
    call touch_file
    mov dx, msg_no_xga
.error:
    call puts
    mov ax, 0x4c01
    int 0x21

puts:
    mov ah, 9
    int 0x21
    ret

touch_file:
    mov ah, 0x3c
    xor cx, cx
    int 0x21
    jc .done
    mov bx, ax
    mov ah, 0x3e
    int 0x21
.done:
    ret

; BIOS MCA POS enumeration; slot 0 is motherboard, 1..8 are expansion slots.
detect_xga:
    mov ax, 0xc400
    int 0x15
    jc .fail
    mov [pos_base], dx
    xor cx, cx
.slot:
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
    add dx, 2                      ; POS byte 1
    in al, dx
    mov [pos1], al
    add dx, 2                      ; POS byte 3 is at base + 4
    in al, dx
    mov [pos3], al
    inc dx                         ; POS byte 4 is at base + 5
    in al, dx
    and al, 0x0f
    mov [pos4], al
.deselect:
    pop cx
    or cx, cx
    jnz .normal_slot
    mov al, 0xff
    out 0x94, al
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
%ifdef SIMULATE_NO_APERTURE
    ; Test hook: 86Box always enables an aperture. Hide both CPU apertures,
    ; as on a 16 MB Model 56/57.
    and byte [pos3], 0xfe
    mov byte [pos4], 0
%endif
    ; io = 0x2100 + ((POS1 & 0x0e) << 3)
    xor ax, ax
    mov al, [pos1]
    and al, 0x0e
    shl ax, 3
    add ax, 0x2100
    mov [io_base], ax
    ; ROM = 0xc0000 + ((POS1 >> 4) * 0x2000).
    ; CP MMIO = ROM + 0x1c00 + (((POS1 & 0x0e)>>1) * 0x80).
    xor eax, eax
    mov al, [pos1]
    shr al, 4
    shl eax, 13
    add eax, 0xc1c00
    xor ebx, ebx
    mov bl, [pos1]
    and bl, 0x0e
    shl ebx, 6
    add eax, ebx
    shr eax, 4
    mov [cp_seg], ax
    ; 1 MB aperture physical address from POS4. Fall back to the 4 MB
    ; aperture from POS3 when the 1 MB aperture is disabled.
    xor eax, eax
    mov al, [pos4]
    shl eax, 20
    or eax, eax
    jnz .ap_ready
    test byte [pos3], 1
    jz .ap_ready
    mov al, [pos3]
    and al, 0xfe
    shl eax, 24
    xor ebx, ebx
    mov bl, [pos1]
    and bl, 0x0e
    shl ebx, 21
    add eax, ebx
.ap_ready:
    mov [aperture], eax
    ; The coprocessor addresses VRAM at the Video Memory Base (POS3 bits
    ; 7-1 plus the XGA instance). IBM documents this address as valid even
    ; when the 4 MB CPU aperture is disabled.
    xor eax, eax
    mov al, [pos3]
    and al, 0xfe
    shl eax, 24
    xor ebx, ebx
    mov bl, [pos1]
    and bl, 0x0e
    shl ebx, 21
    add eax, ebx
    mov [cp_aperture], eax
    clc
    ret

set_xga_mode:
    mov dx, 0x3c3
    mov al, 1
    out dx, al
    mov si, mode_table
.next:
    lodsb
    cmp al, 0xff
    je .done
    mov bl, al
    xor ah, ah
    mov dx, [io_base]
    add dx, ax
    lodsb
    mov ah, [si]
    inc si
    cmp bl, 0x0a
    je .indexed
    mov al, ah
    out dx, al
    jmp .next
.indexed:
    out dx, ax
    jmp .next
.done:
    ret

; Probe two banks separated by 512 KB; a 512 KB card may mirror page 12.
probe_vram:
    mov dx, [io_base]
    add dx, 8
    mov ax, 0xa000
    mov es, ax
    mov al, 4
    out dx, al
    mov byte [es:0], 0x55
    mov al, 12
    out dx, al
    mov byte [es:0], 0xa5
    cmp byte [es:0], 0xa5
    jne .fail
    mov al, 4
    out dx, al
    cmp byte [es:0], 0x55
    jne .fail
    xor al, al
    out dx, al
    clc
    ret
.fail:
    xor al, al
    out dx, al
    stc
    ret

; XGA palette port: index at I/O+0x0a, RGB stream at I/O+0x0b.
%if TEST_MODE = 3
open_image:
    mov ax, 0x3d00
    mov dx, image_name
    int 0x21
    jc .fail
    mov [image_handle], ax
    mov bx, ax
    mov ax, 0x4200                 ; palette is embedded in the COM
    xor cx, cx
    mov dx, 768
    int 0x21
    jc .close_fail
    clc
    ret
.close_fail:
    mov bx, [image_handle]
    mov ah, 0x3e
    int 0x21
.fail:
    stc
    ret

; Expand each fixed-Huffman DEFLATE page into the work buffer before VRAM copy.
; HW_FIX reads the file in large blocks, as XBALLS does: about 17 DOS reads
; replace 300 small ones that could each miss the next floppy sector.
load_image:
    mov word [load_bank], 4
    mov word [load_offset], 0xb000
    mov word [loaded_pages], 0
%ifdef HW_FIX
    mov word [read_pos], IMAGE_READ_BUF
    mov word [read_end], IMAGE_READ_BUF
%endif
    mov bp, SOURCE_PAGES
.read_page:
%ifdef HW_FIX
    mov si, [read_pos]
    mov ax, [read_end]
    sub ax, si                     ; buffered bytes
    cmp ax, 2
    jb .refill
    mov cx, [si]
    or cx, cx
    jz .fail
    cmp cx, 4096
    ja .fail
    mov [chunk_bytes], cx
    add cx, 2
    cmp ax, cx
    jae .inflate
.refill:                           ; keep the partial page, read the rest
    push ds
    pop es
    mov cx, ax
    mov di, IMAGE_READ_BUF
    cld
    rep movsb
    mov word [read_pos], IMAGE_READ_BUF
    mov [read_end], di
    mov dx, di
    mov cx, IMAGE_READ_BUF + IMAGE_READ_BYTES
    sub cx, di
    mov bx, [image_handle]
    mov ah, 0x3f
    int 0x21
    jc .fail
    or ax, ax
    jz .fail                       ; file ends inside a page
    add [read_end], ax
    jmp .read_page
.inflate:
    add si, 2
%else
    mov bx, [image_handle]
    mov ah, 0x3f
    mov cx, 2
    mov dx, chunk_bytes
    int 0x21
    jc .fail
    cmp ax, 2
    jne .fail
    mov cx, [chunk_bytes]
    or cx, cx
    jz .fail
    cmp cx, 4096
    ja .fail
    mov bx, [image_handle]
    mov ah, 0x3f
    mov dx, image_page
    int 0x21
    jc .fail
    cmp ax, [chunk_bytes]
    jne .fail
%endif
    push ds
    pop es
    call inflate_page
    jc .fail
%ifdef HW_FIX
    mov ax, [input_end]
    mov [read_pos], ax
%endif
    mov si, image_page + 4096
    mov ax, 0xa000
    mov es, ax
    mov bx, [load_bank]
    call select_bank
    mov di, [load_offset]
    mov cx, 2048
    cld
    rep movsw
    add word [load_offset], 4096
    jnz .next
    inc word [load_bank]
.next:
    inc word [loaded_pages]
    call progress_update
    dec bp
    jnz .read_page
    mov bx, [image_handle]
    mov ah, 0x3e
    int 0x21
    clc
    ret
.fail:
    mov bx, [image_handle]
    mov ah, 0x3e
    int 0x21
    stc
    ret

%ifdef HW_FIX
; Table-driven fixed-Huffman inflate. In: SI = compressed page and
; [chunk_bytes]. EDX holds the unread bits, lowest first, and CH counts them.
; The look-ahead may read up to 4 bytes past the page.
%macro FILL_BITS 0                 ; leaves at least 16 bits in EDX
    cmp ch, 16
    ja %%ready
    cmp si, [input_limit]
    ja .fail
    movzx eax, word [si]
    add si, 2
    mov cl, ch
    shl eax, cl
    or edx, eax
    add ch, 16
%%ready:
%endmacro

%macro TAKE_BITS 0                 ; CL extra bits, LSB first, into BX
    mov bx, 1
    shl bx, cl
    dec bx
    and bx, dx
    shr edx, cl
    sub ch, cl
%endmacro

inflate_page:
    cld
    mov ax, si
    add ax, [chunk_bytes]
    mov [input_end], ax
    add ax, 2                      ; last legal look-ahead read
    mov [input_limit], ax
    mov di, image_page + 4096
    xor edx, edx
    xor cx, cx
    FILL_BITS
    mov al, dl
    and al, 7
    cmp al, 3                      ; one final fixed-Huffman block
    jne .fail
    shr edx, 3
    sub ch, 3
.symbol:
    FILL_BITS
    mov bx, dx
    and bx, 511
    add bx, bx
    mov ax, [fixed_codes + bx]     ; symbol | code length << 12
    mov cl, ah
    shr cl, 4
    shr edx, cl
    sub ch, cl
    and ah, 0x0f
    cmp ax, 256
    je .done
    ja .match
    cmp di, image_page + 8192
    jae .fail
    stosb
    jmp .symbol
.match:
    sub ax, 257
    cmp ax, 28
    ja .fail
    mov bx, ax
    mov cl, [length_extra + bx]
    add bx, bx
    mov ax, [length_base + bx]
    TAKE_BITS                      ; at least 7 bits remain after the code
    add ax, bx
    mov [match_count], ax
    FILL_BITS
    mov bx, dx
    and bx, 31
    shr edx, 5
    sub ch, 5
    FILL_BITS                      ; up to 13 extra distance bits
    mov bl, [reverse5 + bx]        ; distance codes are sent MSB first
    cmp bx, 29
    ja .fail
    mov cl, [distance_extra + bx]
    add bx, bx
    mov ax, [distance_base + bx]
    TAKE_BITS
    add ax, bx
    mov bx, di
    sub bx, image_page + 4096
    cmp ax, bx
    ja .fail
    mov bx, di
    add bx, [match_count]
    cmp bx, image_page + 8192
    ja .fail
    push cx
    push si
    mov si, di
    sub si, ax
    mov cx, [match_count]
    rep movsb
    pop si
    pop cx
    jmp .symbol
.done:
    cmp di, image_page + 8192
    jne .fail
    mov al, ch
    shr al, 3
    xor ah, ah                     ; whole bytes read ahead
    neg ax
    add ax, si
    cmp ax, [input_end]
    jne .fail
    clc
    ret
.fail:
    stc
    ret
%else
inflate_page:
    cld
    mov si, image_page
    mov ax, si
    add ax, [chunk_bytes]
    mov [input_end], ax
    mov di, image_page + 4096
    mov byte [bits_left], 0
    mov cx, 3
    call read_bits
    jc .fail
    cmp bx, 3                       ; one final fixed-Huffman block
    jne .fail
.symbol:
    call read_code
    jc .fail
    cmp ax, 256
    je .done
    ja .match
    cmp di, image_page + 8192
    jae .fail
    stosb
    jmp .symbol
.match:
    sub ax, 257
    cmp ax, 28
    ja .fail
    mov bx, ax
    shl bx, 1
    mov ax, [length_base + bx]
    mov [match_count], ax
    shr bx, 1
    xor cx, cx
    mov cl, [length_extra + bx]
    jcxz .length_ready
    call read_bits
    jc .fail
    add [match_count], bx
.length_ready:
    mov cx, 5
    xor bx, bx
.distance_code:
    call read_bit
    jc .fail
    shl bx, 1
    or bl, al
    loop .distance_code
    cmp bx, 29
    ja .fail
    mov cl, [distance_extra + bx]
    shl bx, 1
    mov ax, [distance_base + bx]
    mov [match_distance], ax
    xor ch, ch
    jcxz .distance_ready
    call read_bits
    jc .fail
    add [match_distance], bx
.distance_ready:
    mov ax, di
    sub ax, image_page + 4096
    cmp [match_distance], ax
    ja .fail
    mov cx, [match_count]
    mov ax, di
    add ax, cx
    cmp ax, image_page + 8192
    ja .fail
    push si
    mov si, di
    sub si, [match_distance]
    rep movsb
    pop si
    jmp .symbol
.done:
    cmp di, image_page + 8192
    jne .fail
    cmp si, [input_end]
    jne .fail
    clc
    ret
.fail:
    stc
    ret

read_bit:
    cmp byte [bits_left], 0
    jne .available
    cmp si, [input_end]
    jae .fail
    lodsb
    mov [bit_value], al
    mov byte [bits_left], 8
.available:
    shr byte [bit_value], 1
    dec byte [bits_left]
    mov al, 0
    adc al, 0
    clc
    ret
.fail:
    stc
    ret

; DEFLATE extra fields are least-significant-bit first.
read_bits:
    xor bx, bx
    mov dx, 1
.next:
    call read_bit
    jc .fail
    or al, al
    jz .zero
    or bx, dx
.zero:
    shl dx, 1
    loop .next
    clc
    ret
.fail:
    stc
    ret

; Huffman codes are transmitted most-significant-bit first.
read_code:
    xor bx, bx
    mov cx, 7
.next:
    call read_bit
    jc .fail
    shl bx, 1
    or bl, al
    loop .next
    cmp bx, 23
    ja .eight
    lea ax, [bx + 256]
    clc
    ret
.eight:
    call read_bit
    jc .fail
    shl bx, 1
    or bl, al
    cmp bx, 0xbf
    ja .high
    sub bx, 0x30
    mov ax, bx
    clc
    ret
.high:
    cmp bx, 0xc7
    ja .nine
    lea ax, [bx + 280 - 0xc0]
    clc
    ret
.nine:
    call read_bit
    jc .fail
    shl bx, 1
    or bl, al
    sub bx, 0x190
    cmp bx, 111
    ja .fail
    lea ax, [bx + 144]
    clc
    ret
.fail:
    stc
    ret
%endif

length_base dw 3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31
            dw 35,43,51,59,67,83,99,115,131,163,195,227,258
length_extra db 0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2
             db 3,3,3,3,4,4,4,4,5,5,5,5,0
distance_base dw 1,2,3,4,5,7,9,13,17,25,33,49,65,97,129
              dw 193,257,385,513,769,1025,1537,2049,3073,4097
              dw 6145,8193,12289,16385,24577
distance_extra db 0,0,0,0,1,1,2,2,3,3,4,4,5,5,6
               db 6,7,7,8,8,9,9,10,10,11,11,12,12,13,13
%ifdef HW_FIX
[list -]                           ; keep the generator loops out of listings
; The next 5 stream bits, reversed into a fixed distance code.
reverse5:
%assign i 0
%rep 32
    db ((i & 1) << 4) | ((i & 2) << 2) | (i & 4) | ((i & 8) >> 2) | (i >> 4)
%assign i i + 1
%endrep
; The next 9 stream bits -> literal/length symbol | code length << 12.
; Bits are stored reversed (r) because Huffman codes are sent MSB first.
align 2
fixed_codes:
%assign i 0
%rep 512
%assign r 0
%assign t i
%rep 9
%assign r (r << 1) | (t & 1)
%assign t t >> 1
%endrep
%if r < 0x60                       ; 7-bit codes 0000000-0010111
    dw (256 + (r >> 2)) | 0x7000
%elif r < 0x180                    ; 8-bit codes 00110000-10111111
    dw ((r >> 1) - 0x30) | 0x8000
%elif r < 0x190                    ; 8-bit codes 11000000-11000111
    dw (280 + (r >> 1) - 0xc0) | 0x8000
%else                              ; 9-bit codes 110010000-111111111
    dw (144 + r - 0x190) | 0x9000
%endif
%assign i i + 1
%endrep
[list +]
%endif

; Unused VRAM starts at 0xe1000. The marker is written only after a
; complete load, and identifies the exact quantized source image.
check_image_cache:
    mov ax, 0xa000
    mov es, ax
    mov bx, 14
    call select_bank
    cmp dword [es:0x2000], 0x42475844  ; "DXGB", loader/sprite revision
    jne .miss
    cmp dword [es:0x2004], IMAGE_CRC
    jne .miss
    cmp byte [es:0x0fff], IMAGE_LAST
    jne .miss
    mov bx, 9
    call select_bank
    cmp byte [es:0x6000], IMAGE_MIDDLE
    jne .miss
    mov bx, 4
    call select_bank
    cmp byte [es:0xb000], IMAGE_FIRST
    jne .miss
    clc
    ret
.miss:
    stc
    ret

mark_image_cache:
    mov ax, 0xa000
    mov es, ax
    mov bx, 14
    call select_bank
    mov dword [es:0x2000], 0x42475844
    mov dword [es:0x2004], IMAGE_CRC
    ret

; Draw a PC1-BMP-inspired loading indicator in the XGA framebuffer.
; The advancing strip represents 150 transferred 4 KB source pages.
progress_init:
    mov ax, 0xa000
    mov es, ax
    cld
    xor bx, bx
    mov bp, 4
    xor ax, ax
.bank:
    call select_bank
    xor di, di
    mov cx, 32768
    rep stosw
    inc bx
    dec bp
    jnz .bank
    call select_bank               ; bank 4, only display bytes
    xor di, di
    mov cx, (SCREEN_W * SCREEN_H - 4 * 65536) / 2
    rep stosw
    mov bx, 2
    call select_bank
    mov al, PROGRESS_COLOR
    mov di, PROGRESS_BASE
    mov cx, 304
    rep stosb
    mov di, PROGRESS_BASE + 11 * SCREEN_W
    mov cx, 304
    rep stosb
    mov di, PROGRESS_BASE + SCREEN_W
    mov cx, 10
.sides:
    mov [es:di], al
    mov [es:di+303], al
    add di, SCREEN_W
    loop .sides
    ret

progress_update:
    push ax
    push bx
    push cx
    push di
    push es
    mov ax, 0xa000
    mov es, ax
    mov bx, 2
    call select_bank
    mov ax, [loaded_pages]
    dec ax
    shl ax, 1
    add ax, PROGRESS_BASE + 2 * SCREEN_W + 2
    mov di, ax
    mov ax, PROGRESS_COLOR * 257
    mov cx, 8
.row:
    mov [es:di], ax
    add di, SCREEN_W
    loop .row
    pop es
    pop di
    pop cx
    pop bx
    pop ax
    ret
%endif

set_palette:
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0064
    out dx, ax
    mov ax, 0x0066
    out dx, ax
    mov ax, 0x0060
    out dx, ax
    mov ax, 0x0061
    out dx, ax
    mov al, 0x65
    out dx, al
    inc dx
%if TEST_MODE = 3
    mov si, image_palette
    mov cx, 768
.color:
    lodsb
    out dx, al
    loop .color
%else
    xor bx, bx
.color:
    ; RRRGGGBB -> three 8-bit DAC components.
    mov ax, bx
    and al, 0xe0
    out dx, al
    mov ax, bx
    and al, 0x1c
    shl al, 3
    out dx, al
    mov ax, bx
    and al, 3
    shl al, 6
    out dx, al
    inc bx
    cmp bx, 256
    jb .color
%endif
    dec dx
    mov ax, 0xff64
    out dx, ax
    ret

; On stage 1, fill visible screen by CPU solely to verify mode and banking.
fill_screen:
    mov ax, 0xa000
    mov es, ax
    xor di, di
    xor bx, bx
    mov word [row], 0
.row:
    mov cx, SCREEN_W
    mov al, [row]
.pixel:
    mov [es:di], al
    inc di
    jnz .no_wrap
    inc bx
    call select_bank
.no_wrap:
    loop .pixel
    inc word [row]
    cmp word [row], SCREEN_H
    jb .row
    ret

; Source is 800*800 bytes at offset 307200 in 1 MB of VRAM.
; CPU loads the image once through the 64 KB banked A000 window.
fill_source:
    mov ax, 0xa000
    mov es, ax
    mov bx, 4
    call select_bank
    mov di, 0xb000
    mov word [row], 0
.row:
    mov word [col], 0
.pixel:
    mov ax, [row]
    cmp ax, 240
    jae .ground
    shr ax, 4
    and al, 0x1c
    or al, 3
    jmp .grid
.ground:
    mov ax, [col]
    and ax, 127
    shr ax, 1
    add ax, 240
    cmp [row], ax
    jb .mountain
    mov ax, [row]
    shr ax, 5
    and al, 0x1c
    or al, 0x84
    jmp .grid
.mountain:
    mov ax, [col]
    shr ax, 4
    and al, 0x1c
    or al, 0xa0
.grid:
    test word [col], 63
    jz .line
    test word [row], 63
    jnz .store
.line:
    mov al, 0xff
.store:
    mov [es:di], al
    inc di
    jnz .bank_ok
    inc bx
    call select_bank
.bank_ok:
    inc word [col]
    cmp word [col], SOURCE_W
    jb .pixel
    inc word [row]
    cmp word [row], SOURCE_H
    jb .row
    ret

select_bank:
    push ax
    push dx
    mov dx, [io_base]
    add dx, 8
    mov ax, bx
    out dx, al
    pop dx
    pop ax
    ret

setup_maps:
    mov ax, [cp_seg]
    mov es, ax
    mov byte [es:0x11], 0
    mov byte [es:0x12], 1            ; destination map A
    mov eax, [cp_aperture]
    mov [es:0x14], eax
    mov word [es:0x18], SCREEN_W-1
    mov word [es:0x1a], SCREEN_H-1
    mov byte [es:0x1c], 3
    mov byte [es:0x12], 2            ; off-screen source map B
    add eax, SOURCE_BASE
    mov [es:0x14], eax
    mov word [es:0x18], SOURCE_W-1
    mov word [es:0x1a], SOURCE_H-1
    mov byte [es:0x1c], 3
    mov byte [es:0x4a], 4            ; color compare disabled
    mov dword [es:0x50], 0xff
    mov dword [es:0x54], 0xff
    mov byte [es:0x48], 3            ; XGA_S
    mov byte [es:0x49], 3
    ret

%if PAN_STYLE = 1
; Scan the 960-pixel-wide source image directly. XGA display start is in
; dwords, and display pitch is expressed in units of eight pixels.
; HW_FIX: IBM XGA counts the start in 8-byte units, so the pan steps 8 pixels
; there and 4 in 86Box (see xga_vsync.inc).
configure_scanout:
%ifdef HW_FIX
    mov cl, [start_shift]
    mov ax, 1
    shl ax, cl
    mov [step_x], ax
%else
    mov word [step_x], 4
%endif
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x7843                  ; 960 / 8 pixels per scan line
    out dx, ax
    mov ax, 0x0044
    out dx, ax
    call set_view
    ret

%endif

; XGA's 64x64 hardware sprite is independent of the scanned framebuffer.
; These register values and sprite-data writes reproduce DREAMS.COM from
; dreams_xga_20260926_193007.img, the version the user verified in 86Box.
setup_sprite_hud:
    pushad
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0830                  ; sprite X = 8
    out dx, ax
    mov ax, 0x0031
    out dx, ax
    mov ax, 0x0032                  ; X hotspot = 0
    out dx, ax
    mov ax, 0x0833                  ; sprite Y = 8
    out dx, ax
    mov ax, 0x0034
    out dx, ax
    mov ax, 0x0035                  ; Y hotspot = 0
    out dx, ax
    mov ax, 0x0038                  ; sprite color 0 = black
    out dx, ax
    mov ax, 0x0039
    out dx, ax
    mov ax, 0x003a
    out dx, ax
    mov ax, 0xff3b                  ; sprite color 1 = white
    out dx, ax
    mov ax, 0xff3c
    out dx, ax
    mov ax, 0xff3d
    out dx, ax
    mov ax, 0x0060                  ; sprite data position = 0
    out dx, ax
    mov ax, 0x0061
    out dx, ax
    mov al, 0x6a                  ; sprite data stream register
    out dx, al
    inc dx
    mov al, 0xaa                  ; four transparent 2-bit pixels
    mov cx, 1024
.clear:
    out dx, al
    loop .clear
    mov word [hud_last_fps], 0xffff
    call update_sprite_hud
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0136                  ; enable hardware sprite
    out dx, ax
    popad
    ret

update_sprite_hud:
    pushad
    mov ax, [hud_fps10]
    cmp ax, [hud_last_fps]
    je .done
    mov [hud_last_fps], ax
    call render_hud
%ifdef HW_FIX
    mov di, hud_sprite
%else
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0060
    out dx, ax
    mov ax, 0x0061
    out dx, ax
    mov al, 0x6a
    out dx, al
    inc dx
%endif
    mov si, hud_canvas
    mov bp, 64 * 10 / 4
.group:
    mov al, 0xaa
    cmp byte [si], 0
    je .pixel1
    xor al, 0x03
.pixel1:
    cmp byte [si+1], 0
    je .pixel2
    xor al, 0x0c
.pixel2:
    cmp byte [si+2], 0
    je .pixel3
    xor al, 0x30
.pixel3:
    cmp byte [si+3], 0
    je .write
    xor al, 0xc0
.write:
%ifdef HW_FIX
    mov [di], al
    inc di
%else
    out dx, al
%endif
    add si, 4
    dec bp
    jnz .group
%ifdef HW_FIX
    ; IBM: Sprite Control must be 0 while the sprite buffer is written, or
    ; the buffer is corrupted. The packed image is sent in one short burst
    ; so the HUD is hidden as briefly as possible.
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0036
    out dx, ax
    mov ax, 0x0060
    out dx, ax
    mov ax, 0x0061
    out dx, ax
    mov al, 0x6a
    out dx, al
    inc dx
    mov si, hud_sprite
    mov cx, 64 * 10 / 4
    cld
    rep outsb
    dec dx
    mov ax, 0x0136
    out dx, ax
%endif
.done:
    popad
    ret

%if PAN_STYLE = 1
set_view:
    movzx eax, word [pan_y]
    imul eax, eax, SOURCE_W
    movzx ebx, word [pan_x]
    add eax, ebx
    add eax, SOURCE_BASE
%ifdef HW_FIX
    jmp write_display_start         ; 8-byte units on IBM XGA, 4 in 86Box
%else
    shr eax, 2
    mov ebx, eax
    mov dx, [io_base]
    add dx, 0x0a
    mov ah, bl
    mov al, 0x40
    out dx, ax
    shr ebx, 8
    mov ah, bl
    mov al, 0x41
    out dx, ax
    shr ebx, 8
    mov ah, bl
    mov al, 0x42                  ; latches start address in 86Box
    out dx, ax
    ret
%endif

; 86Box skips unmodified VRAM pages during scanout. Rewriting one unchanged
; byte per 4 KB page marks the source image for redraw after a start change.
refresh_source_pages:
    push ax
    push bx
    push si
    push bp
    push es
    mov ax, 0xa000
    mov es, ax
    mov bx, 4
    call select_bank
    mov si, 0xb000
    mov bp, SOURCE_PAGES          ; pages 0x4b000 through 0xe0000
.page:
    mov al, [es:si]
    mov [es:si], al
    add si, 4096
    jnz .next
    inc bx
    call select_bank
.next:
    dec bp
    jnz .page
    pop es
    pop bp
    pop si
    pop bx
    pop ax
    ret
%endif

%if PAN_STYLE != 2
; Synchronize the BitBLT or display-start change to a new vertical retrace.
; Input Status 1 bit 3 is also driven by 86Box's XGA scanout. Bounded
; polling keeps the demo responsive if a machine does not expose the bit.
wait_vsync:
%ifdef HW_FIX
    jmp wait_retrace
%else
    push ax
    push cx
    push dx
    mov dx, 0x3da
    mov cx, 0xffff
.leave_retrace:
    in al, dx
    test al, 8
    jz .wait_retrace
    loop .leave_retrace
    jmp .timeout
.wait_retrace:
    mov cx, 0xffff
.rise:
    in al, dx
    test al, 8
    jnz .synced
    loop .rise
.timeout:
    stc
    jmp .done
.synced:
    clc
.done:
    pop dx
    pop cx
    pop ax
    ret
%endif

%ifdef HW_FIX
%include "xga_vsync.inc"
%endif
%endif

; Count completed panorama steps over at least 36 BIOS clock ticks (~2 s).
; A slow frame can span several seconds; tick subtraction preserves that time.
; This measures the guest animation loop, not host-window presentation.
update_fps:
    pushad
    xor ah, ah
    int 0x1a
    movzx eax, cx
    shl eax, 16
    mov ax, dx
    mov [fps_now], eax
    cmp byte [fps_started], 0
    jne .elapsed
    mov [fps_start], eax
    mov byte [fps_started], 1
    jmp .done                      ; this completed frame precedes the timer
.elapsed:
    inc word [hud_frames]
    mov ebx, eax
    sub ebx, [fps_start]
    jnc .delta_ready
    add ebx, 0x1800b0             ; BIOS midnight rollover
.delta_ready:
    cmp ebx, 36
    jb .done
    movzx eax, word [hud_frames]
    mov ecx, 182                  ; 18.2 ticks/s * 10 for tenths
    mul ecx
    xor edx, edx
    div ebx
    cmp eax, 9999
    jbe .store
.cap:
    mov ax, 9999
.store:
    mov [hud_fps10], ax
    mov eax, [fps_now]
    mov [fps_start], eax
    mov word [hud_frames], 0
.done:
    popad
    ret

restore_hud:
    cmp byte [hud_active], 0
    je .done
    mov eax, [hud_old_addr]
    mov [hud_work_addr], eax
    mov si, hud_saved
    call copy_to_vram
.done:
    ret

show_hud:
%if PAN_STYLE = 1
    ; Legacy VRAM text path is retained so the verified 193007 DREAMS
    ; binary remains reproducible. The active FPS path is the sprite above.
    movzx eax, word [pan_y]
    add eax, 8
    imul eax, eax, SOURCE_W
    movzx ebx, word [pan_x]
    add eax, ebx
    add eax, SOURCE_BASE + 8
    mov [hud_old_addr], eax
    mov [hud_work_addr], eax
    mov word [hud_pitch], SOURCE_W
%else
    mov dword [hud_old_addr], 2 * SCREEN_W + 8
    mov eax, [hud_old_addr]
    mov [hud_work_addr], eax
    mov word [hud_pitch], SCREEN_W
%endif
    mov si, hud_saved
    call copy_from_vram
    call render_hud
    mov eax, [hud_old_addr]
    mov [hud_work_addr], eax
    mov si, hud_canvas
    call copy_to_vram
    mov byte [hud_active], 1
    ret

; Rectangle copy: 64 x 10 bytes at hud_work_addr.
; Recompute the bank for each row and also handle a row crossing a bank edge.
copy_from_vram:
    pushad
    push es
    mov ax, 0xa000
    mov es, ax
    mov bp, 10
.row:
    mov eax, [hud_work_addr]
    mov ebx, eax
    shr ebx, 16
    mov di, ax
    call select_bank
    mov cx, 64
.pixel:
    mov al, [es:di]
    mov [si], al
    inc si
    inc di
    jnz .same_bank
    inc bx
    call select_bank
.same_bank:
    loop .pixel
    movzx eax, word [hud_pitch]
    add [hud_work_addr], eax
    dec bp
    jnz .row
    pop es
    popad
    ret

copy_to_vram:
    pushad
    push es
    cld
    mov ax, 0xa000
    mov es, ax
    mov bp, 10
.row:
    mov eax, [hud_work_addr]
    mov ebx, eax
    shr ebx, 16
    mov di, ax
    call select_bank
    mov cx, 64
.pixel:
    lodsb
    mov [es:di], al
    inc di
    jnz .same_bank
    inc bx
    call select_bank
.same_bank:
    loop .pixel
    movzx eax, word [hud_pitch]
    add [hud_work_addr], eax
    dec bp
    jnz .row
    pop es
    popad
    ret

render_hud:
    pushad
    push es
    push ds
    pop es
    cld
    mov di, hud_canvas
    mov cx, 64 * 10
    xor al, al
    rep stosb
    mov ax, [hud_fps10]
    mov bx, 10
    xor dx, dx
    div bx
    add dl, 4
    mov [hud_text+8], dl          ; tenths
    xor dx, dx
    div bx
    add dl, 4
    mov [hud_text+6], dl          ; ones
    xor dx, dx
    div bx
    add dl, 4
    mov [hud_text+5], dl          ; tens
    add al, 4
    mov [hud_text+4], al          ; hundreds
%if PAN_STYLE != 2
    mov byte [hud_text+9], 15     ; blank when running without VSYNC wait
    cmp byte [vsync_enabled], 0
    je .mode_ready
%ifdef HW_FIX
    mov byte [hud_text+9], 16     ; V marks synchronized panning
%else
    mov byte [hud_text+9], 2      ; S marks synchronized panning
%endif
.mode_ready:
%endif
    mov word [hud_char_base], hud_canvas + 65
    xor bx, bx
.char:
    mov al, [hud_text+bx]
    mov cl, 7
    mul cl
    mov si, hud_glyphs
    add si, ax
    mov di, [hud_char_base]
    mov bp, 7
.row:
    mov dl, [si]
    mov cx, 5
.bit:
    test dl, 0x10
    jz .skip
    mov byte [di], PROGRESS_COLOR
.skip:
    shl dl, 1
    inc di
    loop .bit
    inc si
    add di, 59
    dec bp
    jnz .row
    add word [hud_char_base], 6
    inc bx
%if PAN_STYLE != 2
    cmp bx, 10
%else
    cmp bx, 9
%endif
    jb .char
    pop es
    popad
    ret

%if PAN_STYLE = 2
; CPU-only comparison: read each 640-byte row through the banked A000
; window into conventional RAM, switch banks, then write the display row.
cpu_blit:
    pushad
    push es
    movzx eax, word [pan_y]
    imul eax, eax, SOURCE_W
    movzx ebx, word [pan_x]
    add eax, ebx
    add eax, SOURCE_BASE
    mov [cpu_src_addr], eax
    mov dword [cpu_dst_addr], 0
    mov bp, SCREEN_H
.row:
    mov ax, 0xa000
    mov es, ax
    mov eax, [cpu_src_addr]
    mov ebx, eax
    shr ebx, 16
    mov di, ax
    call select_bank
    mov si, image_page
    mov cx, SCREEN_W
.read:
    mov al, [es:di]
    mov [si], al
    inc si
    inc di
    jnz .read_same_bank
    inc bx
    call select_bank
.read_same_bank:
    loop .read

    mov eax, [cpu_dst_addr]
    mov ebx, eax
    shr ebx, 16
    mov di, ax
    call select_bank
    mov si, image_page
    mov cx, SCREEN_W
    cld
.write:
    lodsb
    mov [es:di], al
    inc di
    jnz .write_same_bank
    inc bx
    call select_bank
.write_same_bank:
    loop .write
    add dword [cpu_src_addr], SOURCE_W
    add dword [cpu_dst_addr], SCREEN_W
    dec bp
    jnz .row
    pop es
    popad
    ret
%endif

full_blit:
    call wait_cp
    jc .failed
    mov word [es:0x70], 0
    mov word [es:0x72], 0
    mov word [es:0x78], 0
    mov word [es:0x7a], 0
    mov dword [es:0x7c], BLT_OP
    call wait_cp
.failed:
    ret

; A small guest-written marker establishes that DOS reached a completed BLT.
; Visual correctness still requires an emulator screenshot or user inspection.
log_first_blit:
    mov ah, 0x3c
    xor cx, cx
    mov dx, log_name
    int 0x21
    jc .done
    mov bx, ax
    mov ah, 0x40
    mov cx, log_end-log_text
    mov dx, log_text
    int 0x21
    mov ah, 0x3e
    int 0x21
    mov ax, [cp_seg]
    mov es, ax
.done:
    ret

wait_cp:
    push cx
    push dx
%ifdef HW_FIX
    mov dx, 2                       ; with the pause: about 2 s at 50 MHz
%else
    mov dx, 64
%endif
.outer:
    mov cx, 0xffff
.inner:
    cmp word [card_id], 0x8fda
    je .xga2
    test byte [es:0x11], 0x80
    jz .done
    jmp .retry
.xga2:
    test byte [es:0x09], 0x80
    jz .done
.retry:
%ifdef HW_FIX
    ; IBM's XGA guide (14.3): each busy-bit read pauses the coprocessor, so
    ; check once per 100 turns of a loop that does not touch the XGA.
    push cx
    mov cx, CP_POLL_PAUSE
.pause:
    loop .pause
    pop cx
%endif
    loop .inner
    dec dx
    jnz .outer
    pop dx
    pop cx
    stc
    ret
.done:
    pop dx
    pop cx
    clc
    ret

restore_mode:
    cmp byte [mode_active], 0
    je .done
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0x0036                  ; disable hardware sprite
    out dx, ax
    mov dx, [io_base]
    inc dx
    xor al, al
    out dx, al
    mov dx, [io_base]
    add dx, 0x0a
    mov ax, 0xff64
    out dx, ax
    mov ax, 0x1550
    out dx, ax
    mov ax, 0x1450
    out dx, ax
    mov ax, 0x0051
    out dx, ax
    mov ax, 0x0454
    out dx, ax
    mov ax, 0x7f70
    out dx, ax
    mov ax, 0x202a
    out dx, ax
    mov dx, [io_base]
    mov al, 1
    out dx, al
    mov dx, 0x3c3
    out dx, al
    mov ax, 0x1202
    mov bl, 0x30
    int 0x10
    xor ah, ah
    mov al, [old_mode]
    int 0x10
.done:
    ret

old_mode db 3
mode_active db 0
pos_base dw 0
card_id dw 0
pos1 db 0
pos3 db 0
pos4 db 0
io_base dw 0
cp_seg dw 0
aperture dd 0
cp_aperture dd 0
row dw 0
col dw 0
pan_x dw 0
pan_y dw 0
step_x dw 1
step_y dw 1
%if PAN_STYLE != 2
%ifdef HW_FIX
vsync_enabled db 1                    ; on at start, as in the other demos
%else
vsync_enabled db 0
%endif
%endif
hud_last_fps dw 0xffff
fps_started db 0
fps_start dd 0
fps_now dd 0
hud_frames dw 0
hud_fps10 dw 0
hud_active db 0
hud_old_addr dd 0
hud_work_addr dd 0
hud_pitch dw SOURCE_W
hud_char_base dw 0
hud_text db 0, 1, 2, 3, 4, 4, 4, 14, 4 ; FPS:000.0
%if PAN_STYLE != 2
    db 15                             ; optional S (V in HW_FIX) at the right
%endif
; Five-bit rows for F, P, S, colon, digits 0..9, and dot.
hud_glyphs:
    db 0x1f,0x10,0x10,0x1e,0x10,0x10,0x10
    db 0x1e,0x11,0x11,0x1e,0x10,0x10,0x10
    db 0x0f,0x10,0x10,0x0e,0x01,0x01,0x1e
    db 0x00,0x04,0x04,0x00,0x04,0x04,0x00
    db 0x0e,0x11,0x13,0x15,0x19,0x11,0x0e
    db 0x04,0x0c,0x04,0x04,0x04,0x04,0x0e
    db 0x0e,0x11,0x01,0x02,0x04,0x08,0x1f
    db 0x1e,0x01,0x01,0x0e,0x01,0x01,0x1e
    db 0x02,0x06,0x0a,0x12,0x1f,0x02,0x02
    db 0x1f,0x10,0x10,0x1e,0x01,0x01,0x1e
    db 0x0e,0x10,0x10,0x1e,0x11,0x11,0x0e
    db 0x1f,0x01,0x02,0x04,0x08,0x08,0x08
    db 0x0e,0x11,0x11,0x0e,0x11,0x11,0x0e
    db 0x0e,0x11,0x11,0x0f,0x01,0x01,0x0e
    db 0x00,0x00,0x00,0x00,0x00,0x04,0x04
%if PAN_STYLE != 2
    times 7 db 0                      ; blank glyph 15
%ifdef HW_FIX
    db 0x11,0x11,0x11,0x11,0x11,0x0a,0x04 ; V, glyph 16
%endif
%endif
hud_saved times 64 * 10 db 0
hud_canvas times 64 * 10 db 0
%ifdef HW_FIX
hud_sprite times 64 * 10 / 4 db 0
%endif
%if TEST_MODE = 3
image_name db 'DREAMS.DAT', 0
image_handle dw 0
load_bank dw 4
load_offset dw 0xb000
loaded_pages dw 0
chunk_bytes dw 0
input_end dw 0
match_count dw 0
match_distance dw 0
%ifdef HW_FIX
input_limit dw 0
read_pos dw 0
read_end dw 0
%else
bits_left db 0
bit_value db 0
%endif
image_palette incbin "assets/DREAMS.DAT", 0, 768
align 2
image_page times 32768 db 0
%endif
%if PAN_STYLE = 2
cpu_src_addr dd 0
cpu_dst_addr dd 0
%endif
msg_start db 'XGA Panorama', 13, 10, '$'
msg_no_xga db 'XGA-1/XGA-2 not found on MCA.', 13, 10, '$'
msg_no_aperture db 'No XGA 1 MB or 4 MB aperture in POS.', 13, 10, '$'
msg_no_vram db 'Panorama needs 1 MB XGA VRAM.', 13, 10, '$'
msg_image_error db 'DREAMS.DAT missing or incomplete.', 13, 10, '$'
msg_cp_timeout db 'XGA coprocessor timeout.', 13, 10, '$'
log_name db 'XGAOK.TXT', 0
log_boot_name db 'XGABOOT.TXT', 0
log_detect_name db 'XGADET.TXT', 0
log_mode_name db 'XGAMODE.TXT', 0
log_xga_error db 'NOXGA.TXT', 0
log_ap_error db 'NOAPER.TXT', 0
log_vram_error db 'NOVRAM.TXT', 0
log_cp_error db 'NOCP.TXT', 0
log_text db 'XGA mode, maps, and first BLT command completed.', 13, 10
log_end:

%include "xga_mode_640.inc"
