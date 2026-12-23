# Portable 86Box Test Setup

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

These templates describe the machines used for the conceptual demo. They omit
host CPU details, window positions, machine UUIDs and local paths. They do not
include DOS, BIOS ROMs, NVR contents, games or bootable images. Recorded results
and the tested emulator fingerprint are in [RESULTS.md](../RESULTS.md).

| Template | Machine | Floppy image in the VM directory |
|---|---|---|
| `vga.cfg` | AMI 286, 12.5 MHz, IBM VGA | `DEMO.IMG`, read-only |
| `mcga.cfg` | IBM PS/2 Model 30, 8 MHz 8086, internal MCGA | `DEMO.IMG`, read-only |
| `tandy.cfg` | Tandy 1000 SX, 4.772728 MHz 8088 | `TANDY.IMG`, read-only |
| `bench-vga.cfg` | Same VGA machine | `BENCH.IMG`, writable |
| `bench-mcga.cfg` | Same MCGA machine | `BENCH.IMG`, writable |
| `integration-dos.cfg` | Same VGA machine | `TEST.IMG`, writable |

Use an 86Box build that implements the original 8086 Model 30 and its internal
MCGA. The Model 30-286 uses VGA and is a different test target. The MCGA
templates explicitly set `hdc_1 = none` to avoid the empty internal fixed-disk
controller's POST error. The recorded tests used the custom 7.0 build identified
in the results; other emulator builds have not been qualified here.

## Prepare a Demo Machine

Start in the project directory after preparing `run/DEMO5` as described in
the [project README](../../README.md). Supply an existing bootable 720 KB DOS
image as `C:\DOS\OWN720.IMG`; the builder preserves its boot sector and system
files. With NASM/Python installed and the needed BIOS ROMs available to 86Box:

```text
New-Item -ItemType Directory -Force tests/local-vga
Copy-Item tests/configs/vga.cfg tests/local-vga/86box.cfg
python tools/floppy.py C:\DOS\OWN720.IMG run/DEMO5 tests/local-vga/DEMO.IMG --command TGE
86Box.exe -P tests/local-vga
```

For MCGA, use `mcga.cfg` and a separate `tests/local-mcga` directory. Each local
VM directory needs its own `86box.cfg` and the image named by that configuration.
`tests/local-*` directories are excluded from Git. Keep new ROM and NVR files
there or in the emulator's normal local resource directories.

At the Sierra menu, press **1**, wait for Space Quest to be highlighted, then
press **F9**. This sequence applies to VGA, MCGA and the Tandy reference. Verify
that the animation starts; reaching the menu or queueing a key is insufficient.

For unattended input, assemble the optional fixture into the prepared copy and
build the image with `--command AUTODEMO` instead:

```text
nasm -f bin tests/autodemo.asm -o run/DEMO5/AUTODEMO.COM
```

The fixture selects Space Quest after about 90 seconds and queues F9 three
seconds later. Its timer handler is an input aid and provides no timing evidence.

## Reference, Benchmark and DOS Integration

For the Tandy reference, build `TANDY.IMG` from the unchanged original demo
directory with `--command "SIERRA -t"`. Use `tandy.cfg` in a separate local VM
directory. Keep the original directory unchanged.

For benchmarks, put `TGEBENCH.COM` in a separate local input directory and build
`BENCH.IMG` with `--command "TGEBENCH /B > BENCH.TXT"`. The benchmark templates
leave the floppy writable so its result can be captured. For the DOS cleanup
fixture, follow [the recorded reproduction steps](../RESULTS.md#reproduce-the-dos-exec-fixture)
and copy `integration-dos.cfg` into the local test machine directory.

These templates make the setup portable; they do not extend the compatibility
claim beyond the exact demo or establish physical hardware/PicoMEM results.
