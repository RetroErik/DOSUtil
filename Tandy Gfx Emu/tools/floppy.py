"""Build an isolated FAT12 boot floppy, preserving DOS system files.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
"""
import argparse
import hashlib
from pathlib import Path
import struct

class Floppy:
    def __init__(self, raw):
        self.disk = bytearray(raw)
        self.bps = struct.unpack_from('<H', raw, 11)[0]
        self.spc = raw[13]
        self.reserved = struct.unpack_from('<H', raw, 14)[0]
        self.fats = raw[16]
        self.entries = struct.unpack_from('<H', raw, 17)[0]
        self.spf = struct.unpack_from('<H', raw, 22)[0]
        if self.bps != 512 or self.spc not in (1, 2) or self.fats != 2:
            raise ValueError('Expected DOS FAT12 floppy with 512-byte sectors')
        self.fs = self.reserved * self.bps
        self.fsize = self.spf * self.bps
        self.rs = self.fs + self.fats * self.fsize
        self.ds = self.rs + self.entries * 32
        self.cb = self.bps * self.spc
        self.limit = (len(raw) - self.ds) // self.cb + 2
    def fat(self, c):
        off = self.fs + c * 3 // 2
        v = int.from_bytes(self.disk[off:off+2], 'little')
        return (v >> 4 if c & 1 else v) & 4095
    def setfat(self, c, value):
        for f in range(self.fats):
            off = self.fs + f * self.fsize + c * 3 // 2
            v = int.from_bytes(self.disk[off:off+2], 'little')
            v = (v & 15) | (value << 4) if c & 1 else (v & 61440) | value
            self.disk[off:off+2] = v.to_bytes(2, 'little')
    def root(self):
        return [i for i in range(self.rs, self.ds, 32) if self.disk[i] not in (0,229)]
    def chain(self, c):
        seen = set()
        while 2 <= c < self.limit:
            if c in seen:
                raise ValueError('FAT cycle')
            seen.add(c)
            yield c
            c = self.fat(c)
    def read(self, i):
        c = struct.unpack_from('<H', self.disk, i+26)[0]
        size = struct.unpack_from('<I', self.disk, i+28)[0]
        return b''.join(self.disk[self.ds+(c-2)*self.cb:self.ds+(c-1)*self.cb]
                        for c in self.chain(c))[:size]
    def clean(self):
        keep = {}
        for i in self.root():
            name = bytes(self.disk[i:i+11])
            if name in (b'IO      SYS', b'MSDOS   SYS', b'COMMAND COM'):
                keep[name] = self.read(i)
                continue
            if self.disk[i+11] & 16:
                raise ValueError('Source floppy contains a directory')
            for c in list(self.chain(struct.unpack_from('<H', self.disk, i+26)[0])):
                self.setfat(c, 0)
            self.disk[i:i+32] = bytes(32)
        if len(keep) != 3:
            raise ValueError('Expected IO.SYS, MSDOS.SYS and COMMAND.COM')
        return keep
    def add(self, name, data):
        stem, _, suffix = name.upper().partition('.')
        if len(stem)>8 or len(suffix)>3:
            raise ValueError('Not an 8.3 file name')
        key = (stem.ljust(8)+suffix.ljust(3)).encode('ascii')
        if any(bytes(self.disk[i:i+11]) == key for i in self.root()):
            raise ValueError('Duplicate file')
        slot = next(i for i in range(self.rs,self.ds,32) if self.disk[i] in (0,229))
        needed = (len(data)+self.cb-1)//self.cb
        clusters = [c for c in range(2,self.limit) if not self.fat(c)][:needed]
        if len(clusters) != needed:
            raise ValueError('Disk full')
        for j,c in enumerate(clusters):
            self.setfat(c,clusters[j+1] if j+1<needed else 4095)
            off = self.ds+(c-2)*self.cb
            self.disk[off:off+self.cb] = data[j*self.cb:(j+1)*self.cb].ljust(self.cb,b'\0')
        self.disk[slot:slot+11] = key
        self.disk[slot+11] = 32
        struct.pack_into('<H',self.disk,slot+26,clusters[0] if clusters else 0)
        struct.pack_into('<I',self.disk,slot+28,len(data))
        assert self.read(slot) == data

if __name__ == '__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('boot',type=Path)
    p.add_argument('files',type=Path)
    p.add_argument('output',type=Path)
    p.add_argument('--command',default='TGE')
    p.add_argument('--720',action='store_true',help='Use a 720 KB BPB for XT/MCGA drives')
    a=p.parse_args()
    raw=a.boot.read_bytes()
    f=Floppy(raw)
    kept=f.clean()
    if a.__dict__['720']:
        raw720=bytearray(737280)
        raw720[:512]=raw[:512]
        raw720[13]=2
        struct.pack_into('<H',raw720,17,112)
        struct.pack_into('<H',raw720,19,1440)
        raw720[21]=0xf9
        struct.pack_into('<H',raw720,22,3)
        struct.pack_into('<H',raw720,24,9)
        f=Floppy(raw720)
        for copy in range(2):
            off=f.fs+copy*f.fsize
            f.disk[off:off+3]=bytes.fromhex('f9ffff')
        for key,data in kept.items():
            name=key[:8].decode().strip()+'.'+key[8:].decode().strip()
            f.add(name,data)
    for path in a.files.iterdir():
        if path.is_file() and path.suffix.upper() != '.JSON':
            f.add(path.name,path.read_bytes())
    f.add('CONFIG.SYS',b'FILES=20\r\nBUFFERS=10\r\n')
    f.add('AUTOEXEC.BAT',('@ECHO OFF\r\nPROMPT $P$G\r\n'+a.command+'\r\n').encode('ascii'))
    if not a.__dict__['720']:
        assert raw[:512] == f.disk[:512]
    assert all(f.read(i)==kept[bytes(f.disk[i:i+11])] for i in f.root() if bytes(f.disk[i:i+11]) in kept)
    assert a.boot.read_bytes() == raw
    a.output.parent.mkdir(parents=True,exist_ok=True)
    if a.output.exists() or a.output.resolve() == a.boot.resolve():
        raise ValueError('Output must be a new path')
    a.output.write_bytes(f.disk)
    print(a.output,hashlib.sha256(f.disk).hexdigest())
