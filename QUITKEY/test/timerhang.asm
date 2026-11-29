; Test fixture only - waits without calling INT 16h.
; QuitKey must use the INT 8 timer hook to terminate this program.
                org     100h
start:
                sti
.wait:
                jmp     .wait
