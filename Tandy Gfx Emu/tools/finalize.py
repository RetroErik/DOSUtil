"""Generate compatibility fingerprints, DOS documentation and a source ZIP.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
"""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile

ROOT=Path(__file__).resolve().parents[1]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def generate():
    profile=json.loads((ROOT/'profiles/demo5.json').read_text())
    for name,expected in profile['files'].items():
        assert sha(ROOT/'research/demo5-original'/name)==expected,f'Original changed: {name}'
    assert (ROOT/'bin/AGI2425.OVL').stat().st_size==512
    overlay=(ROOT/'bin/AGI2425.OVL').read_bytes()
    assert all(overlay[i]==0xe9 for i in range(0,21,3))
    assert overlay[0x170]==0x50 and overlay[0x1e0:]==bytes(32)
    assert (ROOT/'run/DEMO5/JR_GRAF.OVL').read_bytes()==overlay
    assert (ROOT/'run/DEMO5/TGE.COM').read_bytes()==(ROOT/'bin/TGE.COM').read_bytes()
    manifest={p.name:{'bytes':p.stat().st_size,'sha256':sha(p)} for p in sorted((ROOT/'bin').iterdir()) if p.suffix in ('.COM','.OVL')}
    manifest['profile']=profile['id']
    (ROOT/'tests/results/build-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    lines=['# Compatibility\n', 'By Dag Erik Hagesæter / Retro Erik using Codex in VS Code\n',
           '| Target | Interpreter | VGA | Genuine MCGA emulation | Physical hardware |',
           '|---|---|---|---|---|',
           '| Sierra AGI Demo Pack 5, Space Quest sequence (non-interactive, 1987) | 2.425 | Animated sequence observed | Animated sequence observed, IBM PS/2 Model 30 8086 | Not tested |',
           '| Full Space Quest I/II or another retail game | Any | Not qualified; original files needed | Not qualified | Not tested |',
           '| PCjr identity / arbitrary direct-hardware game | Any | Unsupported | Unsupported | Not tested |',
           '\n## Exact original files\n',
           'The original ZIP SHA256 is `e1286da14f637c7e885de4852b2e1df02ba0c90ddaaac20e2c8bbcb9db577bfa`.\n',
           '| File | Bytes | SHA256 |','|---|---:|---|']
    for name,digest in profile['files'].items():
        lines.append(f'| `{name}` | {(ROOT/"research/demo5-original"/name).stat().st_size} | `{digest}` |')
    lines+=['\n## Current binaries\n','| File | Bytes | SHA256 |','|---|---:|---|']
    for name,data in manifest.items():
        if isinstance(data,dict):lines.append(f'| `{name}` | {data["bytes"]} | `{data["sha256"]}` |')
    lines+=['\nAll original files are checked before preparing a copy. Runtime CRC/length checks',
            'cover the patched AGI and replacement JR_GRAF.OVL. See the generated',
            '`PATCHLOG.JSON` for the prepared-copy hashes. This is one distribution,',
            'not a family-wide AGI compatibility claim.']
    (ROOT/'docs/COMPATIBILITY.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    write_dos_readme()

def write_dos_readme():
    txt=r'''TANDY GFX EMU - CONCEPTUAL DOS DEMO

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
https://www.youtube.com/@RetroErik

A conceptual demo to test whether a game written for native Tandy
16-colour graphics can run on VGA/MCGA PCs. Research indicates that
this is technically possible using game-specific patches and drivers.

This build supports one exact PUBLIC, NON-INTERACTIVE game demo:
Sierra AGI Demo Pack 5 (1987), interpreter 2.425, Space Quest sequence.
It is not verified support for full Space Quest or other retail games.

PURPOSE AND PRACTICAL NEED
The practical need for dedicated Tandy graphics translation is limited.
Many Tandy-capable games also support EGA or VGA; others offer CGA
composite graphics. Dag Erik Hagesæter / Retro Erik has already developed
CGA Composite to VGA for displaying CGA composite graphics on VGA PCs:
https://github.com/RetroErik/CGA-Composite-to-VGA

This project is a feasibility experiment for one native Tandy path.
General Tandy compatibility would require further per-game work.
Research and design notes: research/SOURCES.md and docs/DESIGN.md.

REQUIREMENTS
640 KB DOS PC with VGA or MCGA. New code uses 8086 instructions.
MS-DOS 6.22 tested in 86Box; DOS 3.3+ intended.
PicoMEM Tandy sound at C0h is optional for graphics, needed for sound.
Physical hardware and actual PicoMEM audio have NOT been verified.

RUN
Use the separate prepared demo folder. From that DOS directory:
  TGE
  TGE /M
  TGE /V -t
  TGE /?
Press 1 to select Space Quest, wait for the highlight, then press F9.
No new game hotkeys are installed.
/M and /V override host detection, not hardware capabilities.
The profile always selects its Tandy graphics/sound identity.
AUTODEMO.COM selects Space Quest after about 90 seconds, then queues F9.

SELF-TEST / BENCHMARK
  TGEBENCH
  TGEBENCH /B > BENCH.TXT
With no arguments, press a key after each source-mode image.
The benchmark performs 32 full conversions for each packed mode.
Time uses BIOS ticks, about 18.2065 ticks/second. Avoid midnight.
There are no PIT changes or retrace waits. Interrupts remain enabled.
These full-frame costs are NOT the AGI dirty-rectangle frame rate.

PREPARE / BUILD ON A MODERN PC
Use NASM and Python. See README.md for full instructions and sources.
  .\BUILD.PS1
  python tools/prepare.py research/demo5-original run/ANOTHER
Output must be new, separate, and inside this project.
All original files are SHA256 checked; unknown versions are refused.
The DOS launcher also checks critical patched file sizes and CRCs.
Copy the prepared directory to the DOS PC; run TGE from that directory.
Python, NASM and development test dependencies are not needed in DOS.
The build itself uses pinned profile data and needs no original game.
For development tests, install requirements-dev.txt and provide the
unchanged demo files in research/demo5-original/.

RESTORE / BACKUPS
Original files are never overwritten. Use the untouched original folder
to restore the original game. Discard only the separate prepared copy
to undo this patch. PATCHLOG.JSON records original and patched hashes.
Do not copy this overlay into unrelated games or AGI versions.

WHAT IT DOES
Original game CPU instructions execute directly. The graphics overlay
expands the native 16-colour AGI artwork into 320x200 BIOS mode 13h.
The shared converter also handles packed Tandy 320x200x16 (four banks)
and 160x200x16 (two banks, doubled horizontally).
Host video BIOS initialization stays usable. MCGA needs no EGA planes,
VGA register tricks, Mode X or extra hardware display pages.
Original PSG OUT C0h code is unchanged. No sound is synthesized.

LIMITS
One non-interactive demo profile. No general TSR interception.
No full retail game profile; exact owned game files are still needed.
No PCjr identity profile, screen shake, arbitrary palette/register
interception, hardware page flips, screenshots hotkey or sound redirect.
Text scrolling and numerical game/sound timing remain unqualified.
Host mode 13h stays at about 70 Hz; no new retrace timing is introduced.
Slow CPUs can still lose game performance to conversion work.
Only normal returns and handled EXEC errors have cleanup support.
Previous screen contents and arbitrary custom fonts/DACs are not saved.

FILES / TESTS
bin/ contains the DOS binaries; src/ contains NASM source.
profiles/ contains exact supported checksums and patch offsets.
docs/ contains design, compatibility and adding-games instructions.
tests/configs/ contains portable 86Box setup templates and instructions.
tests/RESULTS.md separates emulator, CPU-simulation and physical tests.
README.md contains clickable sources, results and screenshots.
New source is MIT licensed. Sierra, IBM, DOS and third-party files
retain their original ownership and terms. They are not in the ZIP.

SOURCE / BINARY PACKAGE
  python tools/finalize.py
Creates dist/TGE-0.1-concept-demo.zip without original game/DOS/ROM files.
Existing archives are preserved. Use --output to choose a new filename.
Use --verify-demo to also check local original and prepared game copies.
'''
    data=txt.replace('\n','\r\n').encode('cp437')
    assert b'Hages\x91ter' in data
    (ROOT/'README.TXT').write_bytes(data)
    (ROOT/'bin/README.TXT').write_bytes(data)
    if (ROOT/'run/DEMO5').is_dir():
        (ROOT/'run/DEMO5/README.TXT').write_bytes(data)

def package(output):
    files=[ROOT/x for x in ('.gitignore','.gitattributes','README.md','README.TXT',
                            'LICENSE','BUILD.PS1','requirements-dev.txt',
                            'bin/TGE.COM','bin/AGI2425.OVL','bin/TGEBENCH.COM',
                            'bin/README.TXT','profiles/demo5.json',
                            'research/SOURCES.md','tests/RESULTS.md','tests/RUNTEST.BAT')]
    for name,patterns in (('src',('*.asm','*.inc')),('docs',('*.md',)),
                          ('tests',('*.py','*.asm')),('tests/configs',('*.cfg','*.md'))):
        for pattern in patterns:
            files+=sorted((ROOT/name).glob(pattern))
    for name in ('activate_test.ps1','build_meta.py','emu.py','finalize.py',
                 'floppy.py','prepare.py','send_scan.ps1'):
        files.append(ROOT/'tools'/name)
    for name in ('asm-tests.json','launcher-tests.json','build-manifest.json',
                 'environment.json','dos-integration.json','benchmarks.json'):
        files.append(ROOT/'tests/results'/name)
    for name in ('READY-VGA-PLAY.png','READY-VGA.png','READY-MCGA.png',
                 'READY-MCGA-PLAY.png','REFERENCE-TANDY.png','tandy-auto.png',
                 'mcga-animation-r7.png','vga-animation-r7.png','DOS-INTEGRATION.png'):
        files.append(ROOT/'tests/screenshots'/name)
    for name in ('bench-vga.txt','bench-mcga.txt','launch-dos.txt','child-exit.txt','missing-child.txt',
                 'before.bin','after.bin','exec-error.bin'):
        files.append(ROOT/'tests/results'/name)
    # Explicit inputs exclude games, boot images, ROMs, dumps and local machines.
    files=sorted(set(files))
    missing=[str(file.relative_to(ROOT)) for file in files if not file.is_file()]
    if missing:
        raise FileNotFoundError('Missing package inputs: '+', '.join(missing))
    path=output if output.is_absolute() else ROOT/output
    path.parent.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(path,'x',zipfile.ZIP_DEFLATED) as z:
        for file in files:
            z.write(file,file.relative_to(ROOT).as_posix())
    print(path,sha(path))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--verify-demo',action='store_true',
                        help='Verify local original/prepared files and refresh compatibility data')
    parser.add_argument('--output',type=Path,default=Path('dist/TGE-0.1-concept-demo.zip'),
                        help='New output ZIP; existing archives are never overwritten')
    args=parser.parse_args()
    try:
        if args.verify_demo:
            generate()
        else:
            write_dos_readme()
        package(args.output)
    except (OSError,ValueError,AssertionError) as exc:
        parser.exit(1,f'ERROR: {exc}\n')
