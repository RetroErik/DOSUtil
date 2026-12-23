"""Optional client for automation-enabled 86Box builds, loopback only.
The tested local 86Box executable does not enable that interface.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
"""
import argparse
import json
from pathlib import Path
import socket

class Emulator:
    def __init__(self, port, token):
        self.sock=socket.create_connection(('127.0.0.1',port),timeout=60)
        self.file=self.sock.makefile('rwb',buffering=0)
        self.command('auth '+Path(token).read_text().strip())
    def command(self, line):
        self.file.write((line+'\n').encode())
        result=json.loads(self.file.readline())
        if not result.get('ok'):
            raise RuntimeError(result)
        return result
    def close(self):
        self.file.close()
        self.sock.close()

if __name__ == '__main__':
    p=argparse.ArgumentParser()
    p.add_argument('port',type=int)
    p.add_argument('token')
    p.add_argument('commands',nargs='+')
    a=p.parse_args()
    e=Emulator(a.port,a.token)
    try:
        for c in a.commands:
            print(json.dumps({'command':c,'result':e.command(c)}))
    finally:
        e.close()
