; Foreground DOS launcher; no installed handlers or sound emulation.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
cpu 8086
bits 16
org 100h
%include "profile.inc"
start:
    cld
    cli
    mov ax,cs
    mov ss,ax
    mov sp,stack_top
    sti
    mov ds,ax
    mov es,ax
    mov [params+4],ax
    mov [params+8],ax
    mov [params+12],ax
    mov bx,(program_end-$$+100h+15)/16
    mov ah,4ah
    int 21h
    jc memory_error
    call save_vectors
    mov ax,0f00h
    int 10h
    mov [saved_mode],al
    mov [saved_page],bh
    mov ah,03h
    int 10h
    mov [saved_cursor],dx
    mov [saved_shape],cx
    xor cx,cx
    mov cl,[80h]
    mov si,81h
.skip:
    jcxz .detect
    cmp byte [si],' '
    jne .option
    inc si
    dec cx
    jmp .skip
.option:
    cmp byte [si],'/'
    jne .copy
    cmp cx,2
    jb usage_error
    mov al,[si+1]
    and al,0dfh
    cmp byte [si+1],'?'
    je usage_error
    cmp al,'V'
    je .manual
    cmp al,'M'
    jne .copy
.manual:
    cmp cx,2
    je .consume
    cmp byte [si+2],' '
    jne .copy
.consume:
    mov [override],al
    add si,2
    sub cx,2
    jcxz .detect
    cmp byte [si],' '
    jne .copy
    jmp .skip
.copy:
    mov [tail],cl
    mov di,tail+1
    rep movsb
    mov byte [di],13
.detect:
    cmp byte [override],0
    jne .host_ok
    mov ax,1a00h
    xor bx,bx
    int 10h
    cmp al,1ah
    jne host_error
    cmp bl,7
    je .vga
    cmp bl,8
    je .vga
    cmp bl,0ah
    jb host_error
    cmp bl,0ch
    ja host_error
    mov dx,mcga_msg
    jmp .identified
.vga:
    mov dx,vga_msg
.identified:
    call print
.host_ok:
    mov dx,agi_file
    mov bp,EXPECTED_AGI_CRC
    mov di,38400
    call verify
    jc version_error
    mov dx,overlay_file
    mov bp,EXPECTED_OVL_CRC
    mov di,512
    call verify
    jc version_error
    mov dx,banner
    call print
    ; Child receives environment, FCBs and original unparsed game arguments.
    mov dx,child
    mov bx,params
    mov ax,4b00h
    int 21h
    mov [cs:exec_flags],ax       ; AX is error on failure.
    pushf
    pop word [cs:exec_status]
    cli
    mov ax,cs
    mov ss,ax
    mov sp,stack_top
    sti
    mov ds,ax
    mov es,ax
    test word [exec_status],1
    jnz .exec_error
    mov ah,4dh
    int 21h
    mov [exit_code],al
    jmp .restore
.exec_error:
    mov byte [exit_code],1
.restore:
    call restore_vectors
    xor ah,ah
    mov al,[saved_mode]
    int 10h
    mov ah,05h
    mov al,[saved_page]
    int 10h
    mov ah,01h
    mov cx,[saved_shape]
    int 10h
    mov ah,02h
    mov bh,[saved_page]
    mov dx,[saved_cursor]
    int 10h
    call restore_vectors
    test word [exec_status],1
    jz .exit
    mov dx,exec_msg
    call print
.exit:
    mov al,[exit_code]
    mov ah,4ch
    int 21h
host_error:
    mov dx,host_msg
    jmp error
version_error:
    mov dx,version_msg
    jmp error
memory_error:
    mov dx,memory_msg
    jmp error
usage_error:
    mov dx,usage
error:
    call print
    mov ax,4c01h
    int 21h
print:
    mov ah,09h
    int 21h
    ret
save_vectors:
    push es
    mov si,vector_list
    mov di,saved_vectors
    mov cx,5
.next:
    lodsb
    mov ah,35h
    int 21h
    mov [di],bx
    mov [di+2],es
    add di,4
    loop .next
    pop es
    ret
restore_vectors:
    mov si,vector_list
    mov di,saved_vectors
    mov cx,5
.next:
    lodsb
    mov dx,[di]
    mov bx,[di+2]
    push ds
    mov ds,bx
    mov ah,25h
    int 21h
    pop ds
    add di,4
    loop .next
    ret
verify:
    ; CRC16/IBM plus exact length, for runtime mix-up/corruption detection.
    ; The preparer separately enforces SHA256 of every supported original.
    mov ax,3d00h
    int 21h
    jc .fail
    mov bx,ax
    mov dx,0ffffh
    xor ax,ax
    mov [file_length],ax
.read:
    push dx
    mov dx,file_buffer
    mov cx,256
    mov ah,3fh
    int 21h
    pop dx
    jc .close_fail
    or ax,ax
    jz .eof
    add [file_length],ax
    jc .close_fail
    mov si,file_buffer
    mov cx,ax
.byte:
    lodsb
    xor dl,al
    push cx
    mov cx,8
.bit:
    shr dx,1
    jnc .next_bit
    xor dx,0a001h
.next_bit:
    loop .bit
    pop cx
    loop .byte
    jmp .read
.eof:
    cmp dx,bp
    jne .close_fail
    cmp [file_length],di
    jne .close_fail
    mov ah,3eh
    int 21h
    ret
.close_fail:
    mov ah,3eh
    int 21h
.fail:
    stc
    ret
banner db 'Tandy Gfx Emu - DEMOPAC5 / AGI 2.425',13,10
       db 'By Dag Erik Hages',91h,'ter / Retro Erik using Codex in VS Code',13,10
       db 'Original Tandy sound: C0h. Host output: BIOS mode 13h.',13,10,'$'
vga_msg db 'Host: VGA',13,10,'$'
mcga_msg db 'Host: MCGA',13,10,'$'
host_msg db 'ERROR: VGA/MCGA BIOS not detected. /V or /M overrides detection.',13,10,'$'
version_msg db 'ERROR: Missing, mixed or unsupported AGI/JR_GRAF.OVL.',13,10
            db 'Prepare a fresh verified DEMOPAC5 copy.',13,10,'$'
memory_msg db 'ERROR: Cannot release memory for child.',13,10,'$'
exec_msg db 'ERROR: Cannot execute SIERRA.COM in current directory.',13,10,'$'
usage db 'Usage: TGE [/V|/M] [game arguments]',13,10
      db 'Use only in a copy produced by tools/prepare.py.',13,10,'$'
child db 'SIERRA.COM',0
agi_file db 'AGI',0
overlay_file db 'JR_GRAF.OVL',0
file_length dw 0
vector_list db 10h,08h,1ch,1fh,43h
saved_vectors times 5 dd 0
file_buffer times 256 db 0
saved_mode db 3
saved_page db 0
saved_cursor dw 0
saved_shape dw 0
override db 0
exit_code db 0
exec_flags dw 0
exec_status dw 0
params dw 0,tail,0,5ch,0,6ch,0
tail db 0,13
     times 127 db 0
align 2
    times 512 db 0
stack_top:
program_end:
