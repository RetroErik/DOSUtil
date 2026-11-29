; XDEMO: waving Retro Erik BOBs, stars and a rotating XGA solid.
; By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
; Build: python tools/make_xdemo_art.py && nasm -f bin -I src/ src/xdemo.asm -o bin/v2/XDEMO.COM
%define XDEMO 1
%include "xga_vector.asm"