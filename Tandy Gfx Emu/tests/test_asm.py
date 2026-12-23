"""Execute assembled 16-bit routines against independent pixel oracles.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
Unicorn is only a development test dependency, never a DOS runtime.
"""
import json
from pathlib import Path
import random
import struct
import sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/vendor'))
from unicorn import Uc, UC_ARCH_X86, UC_MODE_16, UC_HOOK_INTR
from unicorn.x86_const import *

def machine(cs=0,ds=0):
    u=Uc(UC_ARCH_X86,UC_MODE_16)
    u.mem_map(0,0x100000)
    for reg,value in ((UC_X86_REG_CS,cs),(UC_X86_REG_DS,ds),
                      (UC_X86_REG_ES,ds),(UC_X86_REG_SS,0x1000)):
        u.reg_write(reg,value)
    return u

def call(u,offset):
    u.reg_write(UC_X86_REG_SP,0xffee)
    u.mem_write(0x1ffee,struct.pack('<H',0xf000))
    cs=u.reg_read(UC_X86_REG_CS)*16
    u.emu_start(cs+offset,cs+0xf000,count=2000000)
    assert u.reg_read(UC_X86_REG_IP)==0xf000,'Routine failed to return'

def test_packed():
    results=[]
    for mode,width,banks,pitch in ((9,320,4,160),(8,160,2,80)):
        for base in (0,0x400):
            u=machine(0,0x2000)
            u.mem_write(0x100,(ROOT/'bin/TGEBENCH.COM').read_bytes())
            src=bytearray([0xa5]*32768)
            expected=bytearray()
            for y in range(200):
                colours=[(x//7+y//5)%16 for x in range(width)]
                for x in range(0,width,2):
                    src[(y%banks)*8192+(y//banks)*pitch+x//2]=colours[x]*16+colours[x+1]
                for colour in colours:
                    expected.extend([colour]*(2 if mode==8 else 1))
            u.mem_write(0x20000+base,bytes(src))
            u.mem_write(0xa0000,bytes([0xee])*65536)
            u.reg_write(UC_X86_REG_ES,0xa000)
            u.reg_write(UC_X86_REG_SI,base)
            u.reg_write(UC_X86_REG_BP,mode)
            call(u,0x103)
            assert bytes(u.mem_read(0xa0000,64000))==expected
            assert bytes(u.mem_read(0xa0000+64000,1536))==bytes([0xee])*1536
            results.append(f'mode {mode}, selected page offset {base:04x}: all 64000 pixels and tail guard PASS')
    return results

def test_overlay():
    u=machine(0x2000,0x4000)
    u.mem_write(0x29350,(ROOT/'bin/AGI2425.OVL').read_bytes())
    original=(ROOT/'research/demo5-original/AGI').read_bytes()
    u.mem_write(0x25477,original[0x5677:0x5696])
    u.mem_write(0x41305,struct.pack('<HH',0x5000,0xa000))
    call(u,0x935f)
    rng=random.Random(42)
    source=bytes(rng.randrange(256) for _ in range(160*168))
    u.mem_write(0x50000,source)
    results=[]
    for x,y,w,h,top in ((0,167,160,168,8),(3,50,17,9,8),(159,167,1,1,0),(0,0,1,1,0)):
        u.mem_write(0xa0000,bytes([0xee])*65536)
        u.mem_write(0x4130f,struct.pack('<H',top))
        u.reg_write(UC_X86_REG_AX,x*256+y)
        u.reg_write(UC_X86_REG_BX,h*256+w)
        call(u,0x935c)
        expected=bytearray([0xee]*65536)
        for row in range(y-h+1,y+1):
            for col in range(x,x+w):
                value=source[row*160+col]&15
                pos=(row+top)*320+col*2
                expected[pos:pos+2]=bytes([value,value])
        assert bytes(u.mem_read(0xa0000,65536))==expected
        results.append(f'AGI blit x={x} bottom={y} w={w} h={h} top={top}: PASS')
        u.mem_write(0xa0000,bytes([0xee])*65536)
        u.reg_write(UC_X86_REG_AX,x*256+y)
        u.reg_write(UC_X86_REG_BX,h*256+w)
        u.reg_write(UC_X86_REG_DX,6)
        call(u,0x9362)
        assert u.reg_read(UC_X86_REG_AX)==x*256+y,'Fill corrupted AH character retained by AGI text renderer'
        for row in range(y-h+1,y+1):
            expected[(row+top)*320+x*2:(row+top)*320+(x+w)*2]=bytes([6])*(w*2)
        assert bytes(u.mem_read(0xa0000,65536))==expected
        results.append(f'AGI fill same rectangle, RGBI brown: PASS')
    return results

def test_clear():
    results=[]
    for left,top,right,bottom,colour in ((0,0,39,24,15),(4,5,28,10,6),(39,24,39,24,4)):
        u=machine(0x2000,0x4000)
        overlay=(ROOT/'bin/AGI2425.OVL').read_bytes()
        assert overlay[0x170]==0x50,'Fixed clear entry is missing'
        u.mem_write(0x29350,overlay)
        u.mem_write(0x29530,bytes([0xcc])*32)  # Runtime AGI workspace destroys overlay tail.
        u.mem_write(0xa0000,bytes([0xee])*65536)
        u.reg_write(UC_X86_REG_BX,colour*256)
        u.reg_write(UC_X86_REG_CX,top*256+left)
        u.reg_write(UC_X86_REG_DX,bottom*256+right)
        call(u,0x94c0)
        expected=bytearray([0xee]*65536)
        for y in range(top*8,(bottom+1)*8):
            expected[y*320+left*8:y*320+(right+1)*8]=bytes([colour])*((right-left+1)*8)
        assert bytes(u.mem_read(0xa0000,65536))==expected
        results.append(f'BIOS text-window clear {left},{top}..{right},{bottom}, RGBI {colour}: PASS')
    return results

if __name__=='__main__':
    result={'packed':test_packed(),'overlay':test_overlay(),'text_clear':test_clear(),
            'scope':'Functional CPU emulation; no hardware timing, BIOS, or adapter claim'}
    path=ROOT/'tests/results/asm-tests.json'
    path.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
