"""Create a bootable 1.44 MB DOS 6.22 XGA demos disk.

Clone the user's DOS 6.22 image, retain and hide its boot files, remove its
setup utilities in the clone, and add the XGA programs plus the indexed artwork.
The source image is never modified.
"""
from argparse import ArgumentParser
from datetime import datetime
from pathlib import Path
import struct

parser = ArgumentParser()
parser.add_argument("--program", choices=("XGAPAN", "DBLIT", "DCPU", "XBALLS", "XVECTOR", "XDEMO", "XDEMO2", "XGADEMO"),
                    default="XGAPAN")
parser.add_argument("--output", help="output filename (default: build timestamp)")
parser.add_argument("--include-xgademo", action="store_true",
                    help="include XGADEMO.COM and its XGAMASK.DAT artwork")
parser.add_argument("--include-cgademo5", action="store_true",
                    help="include the standalone CGADEMO5.COM program from assets/")
parser.add_argument("--include-des", action="store_true",
                    help="include DES.COM and DESCRIPT.ION in the floppy root")
parser.add_argument("--source", type=Path,
                    help="bootable DOS 6.22 source image (default: archived v1 disk)")
parser.add_argument("--bin-dir", type=Path, default=Path("bin") / "v2",
                    help="folder with the programs and for the image (default: bin/v2)")
parser.add_argument("--note", help="extra ASCII line for BUILD.TXT")
args = parser.parse_args()
build_time = datetime.now().astimezone()
if args.output is None:
    prefix = ("XGADEMO" if args.program == "XGADEMO"
              else "xdemo2_v2" if args.program == "XDEMO2"
              else "xdemo_v2" if args.program == "XDEMO"
              else "xga_balls_v2" if args.program == "XBALLS"
              else "xga_vector_v2" if args.program == "XVECTOR"
              else "xgapan_v2")
    args.output = f"{prefix}_{build_time:%Y%m%d_%H%M%S}.img"
fat_date = ((build_time.year - 1980) << 9) | (build_time.month << 5) | build_time.day
fat_time = (build_time.hour << 11) | (build_time.minute << 5) | (build_time.second // 2)

root = Path(__file__).resolve().parents[1]
source = args.source or (root / "versions" / "v1" / "bin"
                         / "dreams_xga_20260926_203522.img")
bin_dir = root / args.bin_dir
target = bin_dir / args.output
target.parent.mkdir(parents=True, exist_ok=True)
disk = bytearray(source.read_bytes())

bps = struct.unpack_from("<H", disk, 11)[0]
spc = disk[13]
reserved = struct.unpack_from("<H", disk, 14)[0]
nfats = disk[16]
roots = struct.unpack_from("<H", disk, 17)[0]
spf = struct.unpack_from("<H", disk, 22)[0]
assert (len(disk), bps, spc, reserved, nfats, roots, spf) == (
    1474560, 512, 1, 1, 2, 224, 9
)
assert disk[510:512] == b"\x55\xaa"
root0 = (reserved + nfats * spf) * bps
data0 = root0 + roots * 32
cluster_bytes = spc * bps
max_cluster = 2 + (len(disk) - data0) // cluster_bytes


def fat_get(cluster):
    off = reserved * bps + cluster * 3 // 2
    word = disk[off] | disk[off + 1] << 8
    return (word >> 4 if cluster & 1 else word) & 0xfff


def fat_set(cluster, value):
    for fat in range(nfats):
        off = (reserved + fat * spf) * bps + cluster * 3 // 2
        word = disk[off] | disk[off + 1] << 8
        if cluster & 1:
            word = (word & 0x000f) | (value << 4)
        else:
            word = (word & 0xf000) | value
        struct.pack_into("<H", disk, off, word)


def root_slots():
    return range(root0, root0 + roots * 32, 32)


keep = {b"IO      SYS", b"MSDOS   SYS", b"COMMAND COM"}
original = bytes(disk)
for entry in root_slots():
    name = bytes(disk[entry:entry + 11])
    if disk[entry] in (0, 0xe5) or name in keep or disk[entry + 11] & 0x08:
        continue
    cluster = struct.unpack_from("<H", disk, entry + 26)[0]
    seen = set()
    while 2 <= cluster < max_cluster:
        assert cluster not in seen, name
        seen.add(cluster)
        following = fat_get(cluster)
        fat_set(cluster, 0)
        if following >= 0xff8:
            break
        cluster = following
    disk[entry] = 0xe5

# Hide the boot files so DIR and DES list only the demos. DOS opens
# CONFIG.SYS, COMMAND.COM and AUTOEXEC.BAT by name, so they still run hidden.
ARCHIVE, SYSTEM, HIDDEN = 0x20, 0x04, 0x02
for entry in root_slots():
    name = bytes(disk[entry:entry + 11])
    if name in keep:
        disk[entry + 11] |= HIDDEN if name == b"COMMAND COM" else HIDDEN | SYSTEM


inserted = {}


def add(name, payload, attributes=ARCHIVE):
    assert len(name) == 11 and payload
    assert not any(disk[p:p + 11] == name for p in root_slots())
    entry = next(p for p in root_slots() if disk[p] in (0, 0xe5))
    needed = (len(payload) + cluster_bytes - 1) // cluster_bytes
    clusters = [c for c in range(2, max_cluster) if fat_get(c) == 0][:needed]
    assert len(clusters) == needed, (name, needed, len(clusters))
    for i, cluster in enumerate(clusters):
        fat_set(cluster, clusters[i + 1] if i + 1 < needed else 0xfff)
        chunk = payload[i * cluster_bytes:(i + 1) * cluster_bytes]
        off = data0 + (cluster - 2) * cluster_bytes
        disk[off:off + len(chunk)] = chunk
    disk[entry:entry + 32] = b"\x00" * 32
    disk[entry:entry + 11] = name
    disk[entry + 11] = attributes
    disk[entry + 13] = ((build_time.second % 2) * 100
                        + build_time.microsecond // 10000)
    struct.pack_into("<H", disk, entry + 14, fat_time)  # created
    struct.pack_into("<H", disk, entry + 16, fat_date)
    struct.pack_into("<H", disk, entry + 18, fat_date)  # last accessed
    struct.pack_into("<H", disk, entry + 22, fat_time)  # DOS DIR uses these
    struct.pack_into("<H", disk, entry + 24, fat_date)
    struct.pack_into("<H", disk, entry + 26, clusters[0])
    struct.pack_into("<I", disk, entry + 28, len(payload))
    inserted[name] = payload
    print(name.decode("ascii"), len(payload), "bytes")


add(b"CONFIG  SYS", b"FILES=20\r\nBUFFERS=10\r\n", ARCHIVE | HIDDEN)
autoexec = ["@echo off"]
if args.program == "XBALLS":
    autoexec += ["echo Press space to go to the next part of the demo.", "pause"]
autoexec.append(args.program)
if args.include_des:
    autoexec.append("DES")
add(b"AUTOEXECBAT", "".join(line + "\r\n" for line in autoexec).encode("ascii"),
    ARCHIVE | HIDDEN)
description = ("XGA Demos collection" if args.include_xgademo
               else "XGA panorama version: 2 (development)")
note = f"{args.note}\r\n" if args.note else ""
add(b"BUILD   TXT", (
    f"{description}\r\n"
    f"{note}"
    f"Build: {build_time:%Y-%m-%d %H:%M:%S %z}\r\n"
    f"Autoexec program: {args.program}.COM\r\n"
).encode("ascii"))
program_files = [
    (b"XGAPAN  COM", "XGAPAN.COM"),
    (b"DBLIT   COM", "DBLIT.COM"),
    (b"DCPU    COM", "DCPU.COM"),
    (b"DREAMS  DAT", "DREAMS.DAT"),
]
program_files.extend([
    (b"XBALLS  COM", "XBALLS.COM"),
    (b"XBALLS  DAT", "XBALLS.DAT"),
    (b"XVECTOR COM", "XVECTOR.COM"),
    (b"XGAPRIM COM", "XGAPRIM.COM"),
    (b"XGAPRIM SYS", "XGAPRIM.SYS"),
])
if args.program == "XDEMO":  # obsolete; build.py no longer assembles it
    program_files.append((b"XDEMO   COM", "XDEMO.COM"))
if args.program == "XDEMO2" or args.include_xgademo:
    program_files.append((b"XDEMO2  COM", "XDEMO2.COM"))
if args.program == "XGADEMO" or args.include_xgademo:
    program_files.extend([
        (b"XGADEMO COM", "XGADEMO.COM"),
        (b"XGAMASK DAT", "XGAMASK.DAT"),
    ])
for name, path in program_files:
    add(name, (bin_dir / path).read_bytes())
if args.include_cgademo5:
    add(b"CGADEMO5COM", (root / "assets" / "CGADEMO5.COM").read_bytes())
if args.include_des:
    add(b"DES     COM", (root.parents[1] / "DES" / "DES.COM").read_bytes())
    descriptions = (root / "assets" / "DESCRIPT.ION").read_text(encoding="ascii")
    add(b"DESCRIPTION", descriptions.replace("\n", "\r\n").encode("ascii"),
        ARCHIVE | HIDDEN)  # 4DOS also keeps DESCRIPT.ION hidden

assert all(disk[reserved * bps + i] == disk[(reserved + spf) * bps + i]
           for i in range(spf * bps))


def read_file(image, name):
    entry = next(p for p in root_slots() if image[p:p + 11] == name)
    size = struct.unpack_from("<I", image, entry + 28)[0]
    cluster = struct.unpack_from("<H", image, entry + 26)[0]
    chunks = []
    seen = set()
    while 2 <= cluster < max_cluster:
        assert cluster not in seen, name
        seen.add(cluster)
        off = data0 + (cluster - 2) * cluster_bytes
        chunks.append(image[off:off + cluster_bytes])
        fat_off = reserved * bps + cluster * 3 // 2
        word = image[fat_off] | image[fat_off + 1] << 8
        following = (word >> 4 if cluster & 1 else word) & 0xfff
        if following >= 0xff8:
            break
        cluster = following
    return b"".join(chunks)[:size]


for name in keep:
    assert read_file(disk, name) == read_file(original, name), name
for name, payload in inserted.items():
    assert read_file(disk, name) == payload, name
    entry = next(p for p in root_slots() if disk[p:p + 11] == name)
    assert struct.unpack_from("<HH", disk, entry + 22) == (fat_time, fat_date)

target.write_bytes(disk)
print(f"Build time: {build_time:%Y-%m-%d %H:%M:%S %z}")
print(target)
