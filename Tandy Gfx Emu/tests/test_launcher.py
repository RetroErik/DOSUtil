"""Run the DOS launcher under simulated DOS/BIOS services.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
These tests do not substitute for EXEC and BIOS testing under real DOS.
"""
import json
from pathlib import Path
import sys
import struct
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/vendor'))
from unicorn import Uc, UC_ARCH_X86, UC_MODE_16, UC_HOOK_INTR
from unicorn.x86_const import *

def run(args=b'',dcc=8,corrupt=False,exec_error=False):
    profile=json.loads((ROOT/'profiles/demo5.json').read_text())
    agi=bytearray((ROOT/'research/demo5-original/AGI').read_bytes())
    for p in profile['patches']:
        o=int(p['offset'],16); new=bytes.fromhex(p['after'])
        agi[o:o+len(new)]=new
    if corrupt: agi[700]^=1
    files={'AGI':bytes(agi),'JR_GRAF.OVL':(ROOT/'bin/AGI2425.OVL').read_bytes()}
    u=Uc(UC_ARCH_X86,UC_MODE_16);u.mem_map(0,0x100000)
    u.mem_write(0x10100,(ROOT/'bin/TGE.COM').read_bytes())
    u.mem_write(0x10080,bytes([len(args)])+args+b'\r')
    for r in (UC_X86_REG_CS,UC_X86_REG_DS,UC_X86_REG_ES,UC_X86_REG_SS):u.reg_write(r,0x1000)
    u.reg_write(UC_X86_REG_SP,0xfffe)
    original_vectors={n:struct.pack('<HH',n*16,0xf000) for n in (0x10,8,0x1c,0x1f,0x43)}
    for n,value in original_vectors.items():u.mem_write(n*4,value)
    result={'output':'','exec':None,'exit':None,'modes':[]}
    handles={}; next_handle=5
    def ptr(seg,off):return u.reg_read(seg)*16+u.reg_read(off)
    def cstr(p,term=b'\0'):
        out=bytearray()
        while bytes(u.mem_read(p,1))!=term:out.extend(u.mem_read(p,1));p+=1
        return out.decode('cp437')
    def cf(value):u.reg_write(UC_X86_REG_EFLAGS,(u.reg_read(UC_X86_REG_EFLAGS)&~1)|int(value))
    def interrupt(u,n,data):
        nonlocal next_handle
        ax=u.reg_read(UC_X86_REG_AX);ah=ax>>8
        if n==0x10:
            if ax==0x1a00:
                u.reg_write(UC_X86_REG_AX,0x1a if dcc else 0)
                u.reg_write(UC_X86_REG_BX,dcc)
            elif ah==15:u.reg_write(UC_X86_REG_AX,0x5003);u.reg_write(UC_X86_REG_BX,0)
            elif ah==3:u.reg_write(UC_X86_REG_DX,0x0304);u.reg_write(UC_X86_REG_CX,0x0607)
            elif ah==0:result['modes'].append(ax&255)
            return
        assert n==0x21,hex(n)
        cf(False)
        if ah==0x4a:return
        if ah==0x35:
            off,seg=struct.unpack('<HH',u.mem_read((ax&255)*4,4))
            u.reg_write(UC_X86_REG_BX,off);u.reg_write(UC_X86_REG_ES,seg)
        elif ah==0x25:
            u.mem_write((ax&255)*4,struct.pack('<HH',u.reg_read(UC_X86_REG_DX),u.reg_read(UC_X86_REG_DS)))
        elif ah==9:result['output']+=cstr(ptr(UC_X86_REG_DS,UC_X86_REG_DX),b'$')
        elif ah==0x3d:
            name=cstr(ptr(UC_X86_REG_DS,UC_X86_REG_DX))
            if name not in files:cf(True);u.reg_write(UC_X86_REG_AX,2);return
            handles[next_handle]=[files[name],0];u.reg_write(UC_X86_REG_AX,next_handle);next_handle+=1
        elif ah==0x3f:
            content,pos=handles[u.reg_read(UC_X86_REG_BX)]
            chunk=content[pos:pos+u.reg_read(UC_X86_REG_CX)]
            if chunk:u.mem_write(ptr(UC_X86_REG_DS,UC_X86_REG_DX),chunk)
            handles[u.reg_read(UC_X86_REG_BX)][1]+=len(chunk)
            u.reg_write(UC_X86_REG_AX,len(chunk))
        elif ah==0x3e:del handles[u.reg_read(UC_X86_REG_BX)]
        elif ah==0x4b:
            p=ptr(UC_X86_REG_ES,UC_X86_REG_BX)
            offset,segment=struct.unpack('<HH',u.mem_read(p+2,4))
            length=u.mem_read(segment*16+offset,1)[0]
            result['exec']=bytes(u.mem_read(segment*16+offset+1,length)).decode()
            for n in original_vectors:u.mem_write(n*4,b'\xad\xde\xef\xbe')
            if exec_error:cf(True);u.reg_write(UC_X86_REG_AX,2)
        elif ah==0x4d:u.reg_write(UC_X86_REG_AX,7)
        elif ah==0x4c:result['exit']=ax&255;u.emu_stop()
        else:raise AssertionError(f'Unexpected DOS service {ax:04x}')
    u.hook_add(UC_HOOK_INTR,interrupt)
    u.emu_start(0x10100,0x1ffff,count=10000000)
    assert result['exit'] is not None,'Launcher failed to exit'
    assert not handles,'Leaked DOS file handles'
    assert all(bytes(u.mem_read(n*4,4))==v for n,v in original_vectors.items()),'Interrupt/font vector not restored'
    return result

if __name__=='__main__':
    results=[]
    for args,dcc in ((b'-t  hello',8),(b'/M -t',0),(b'/V -e',0),(b'-t',12)):
        r=run(args,dcc)
        expected=args[3:] if args.startswith((b'/M ',b'/V ')) else args
        assert r['exec']==expected.decode() and r['exit']==7 and r['modes']==[3]
        results.append({'case':f'arguments {args!r}, DCC {dcc}','result':'PASS'})
    for case,kw in (('unsupported host',{'dcc':0}),('changed game',{'corrupt':True})):
        r=run(**kw);assert r['exec'] is None and r['exit']==1
        results.append({'case':case,'result':'PASS'})
    r=run(exec_error=True);assert r['exit']==1 and r['modes']==[3]
    results.append({'case':'EXEC error restores video and returns failure','result':'PASS'})
    (ROOT/'tests/results/launcher-tests.json').write_text(json.dumps(results,indent=2)+'\n')
    print(json.dumps(results,indent=2))
