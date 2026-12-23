"""Build the XGA Demos programs and, optionally, the bootable floppy image.

Assembles the eight programs and XGAPRIM.SYS from src/ with listings, copies their run-time
files from assets/, and can call make_dreams_floppy.py for the combined disk.
--aperture-fix and --hw-fix build the two fixed releases beside bin/v2.
The obsolete XDEMO (src/xdemo.asm) is kept as source only and not built.

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
"""
from argparse import ArgumentParser
from datetime import date
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = (
    ("XGAPAN", "xga_dreams.asm", ()),
    ("DBLIT", "xga_dreams.asm", ("PAN_STYLE=0",)),
    ("DCPU", "xga_dreams.asm", ("PAN_STYLE=2",)),
    ("XBALLS", "xga_balls.asm", ()),
    ("XVECTOR", "xga_vector.asm", ()),
    ("XDEMO2", "xdemo2.asm", ()),
    ("XGADEMO", "xgademo.asm", ()),
    ("XGAPRIM", "xga_primary.asm", ()),
    ("XGAPRIM.SYS", "xga_primary.asm", ("SYS",)),
)
RUNTIME_FILES = ("DREAMS.DAT", "XBALLS.DAT", "XGAMASK.DAT")
APERTURE_NOTE = "Aperture fix: no 1 MB or 4 MB XGA aperture required"
HW_NOTE = ("Hardware fix: XGA retrace latch, 8-byte display start units, page flips, "
           "palette raster bars, blitter busy waits, sprite HUD upload, "
           "live XVECTOR Boing Ball (R toggles cache)")

parser = ArgumentParser(description="Build the XGA Demos programs and boot disk.")
parser.add_argument("--aperture-fix", action="store_true",
                    help="assemble with APERTURE_FIX into bin/v2-aperture-fix")
parser.add_argument("--hw-fix", action="store_true",
                    help="assemble with APERTURE_FIX and HW_FIX into bin/v2-hw-fix")
parser.add_argument("--disk", action="store_true",
                    help="also make the bootable 1.44 MB disk, which starts XBALLS")
parser.add_argument("--output",
                    help="disk image filename "
                         "(default: XGA-Demos[-ApertureFix|-HwFix]_YYYY-MM-DD.img)")
parser.add_argument("-D", "--define", action="append", default=[], metavar="NAME[=VALUE]",
                    help="extra NASM define for a test build; needs --out-dir")
parser.add_argument("--out-dir", type=Path,
                    help="output folder relative to xga-demo "
                         "(default: bin/v2, bin/v2-aperture-fix or bin/v2-hw-fix)")
args = parser.parse_args()

if args.define and args.out_dir is None:
    parser.error("-D needs --out-dir, so test builds stay out of the release folders")
if shutil.which("nasm") is None:
    parser.error("NASM was not found on PATH")

aperture_fix = args.aperture_fix or args.hw_fix
release = "v2-hw-fix" if args.hw_fix else "v2-aperture-fix" if aperture_fix else "v2"
out_dir = args.out_dir or Path("bin") / release
(ROOT / out_dir).mkdir(parents=True, exist_ok=True)
defines = ((["APERTURE_FIX"] if aperture_fix else []) + (["HW_FIX"] if args.hw_fix else [])
           + args.define)

# NASM finds %include and incbin files relative to the working directory and -I.
for name, source, extra in PROGRAMS:
    filename = name if "." in name else f"{name}.COM"
    program = out_dir / filename
    command = ["nasm", "-f", "bin", "-I", "src/"]
    command += [f"-D{define}" for define in (*defines, *extra)]
    listing = out_dir / f"{filename.replace('.', '_')}.lst"
    command += [f"src/{source}", "-o", str(program), "-l", str(listing)]
    subprocess.run(command, cwd=ROOT, check=True)
    print(f"{program.as_posix()}: {(ROOT / program).stat().st_size} bytes")

for name in RUNTIME_FILES:
    shutil.copyfile(ROOT / "assets" / name, ROOT / out_dir / name)
print(f"Copied {', '.join(RUNTIME_FILES)} from assets/")

if args.disk:
    suffix = "-HwFix" if args.hw_fix else "-ApertureFix" if aperture_fix else ""
    output = args.output or f"XGA-Demos{suffix}_{date.today():%Y-%m-%d}.img"
    notes = (([APERTURE_NOTE] if aperture_fix else [])
             + ([HW_NOTE] if args.hw_fix else []))
    if args.define:
        notes.append("Test defines: " + " ".join(args.define))
    command = [sys.executable, str(ROOT / "tools" / "make_dreams_floppy.py"),
               "--program", "XBALLS", "--include-xgademo",
               "--include-des", "--bin-dir", str(out_dir), "--output", output]
    if notes:
        command += ["--note", "; ".join(notes)]
    subprocess.run(command, check=True)
