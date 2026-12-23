# Tandy Gfx Emu

A **conceptual demo** to test whether a game written for native Tandy
16-colour graphics can run on VGA/MCGA PCs. [Research](research/SOURCES.md)
indicates that this is technically possible through game-specific patches
and replacement graphics drivers. The current proof of concept runs the
**Space Quest sequence in Sierra AGI Demo Pack 5, interpreter 2.425**, in
86Box. This is a non-interactive commercial game demonstration; full-game
support and physical hardware remain unverified.

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code**

[Retro Erik on YouTube](https://www.youtube.com/@RetroErik)

![Platform](https://img.shields.io/badge/platform-real_DOS-blue)
![CPU](https://img.shields.io/badge/instructions-8086-orange)
![Language](https://img.shields.io/badge/language-NASM-yellow)
![License](https://img.shields.io/badge/new_source-MIT-green)

## Overview

The practical need for dedicated Tandy graphics translation is limited.
Many Tandy-capable games also support EGA or VGA, and others offer CGA
composite graphics. Dag Erik Hagesæter / Retro Erik has already developed
[CGA Composite to VGA](https://github.com/RetroErik/CGA-Composite-to-VGA)
for displaying CGA composite graphics on VGA PCs. This project therefore
serves primarily as a feasibility experiment and a reference for future
game-specific work.

The game executes directly on the PC CPU. A replacement graphics overlay
expands the original 16-colour artwork into BIOS mode 13h. A verified patch
selects Tandy identity and the replacement overlay while retaining the host
video BIOS. Original Tandy sound instructions continue writing to **C0h**.

| Item | Current implementation |
|---|---|
| Status | Conceptual demo; one exact distribution tested in 86Box |
| Game profile | `demo5-2425`, Sierra AGI Demo Pack 5 (1987), AGI 2.425 |
| Game graphics | Native Tandy mode 09h path; AGI logical 160x168 picture doubled to 320 pixels |
| Generic converter | Packed 320x200x16 and 160x200x16, with interleaved banks |
| Host output | BIOS 13h, linear 320x200, first 16 DAC entries hold RGBI |
| DOS | Tested with MS-DOS 6.22; DOS 3.3 or later intended |
| CPU | All new DOS assembly restricted to 8086 instructions |
| Memory | 640 KB conventional RAM test configurations; launcher about 2.3 KB including PSP |
| Sound | Original game PSG writes to PicoMEM at C0h; no software synthesis |
| Emulation tests | 86Box: 12.5 MHz 286 + IBM VGA; 8 MHz 8086 PS/2 Model 30 MCGA; Tandy 1000 SX reference |
| Physical hardware | Not tested; PicoMEM output not electrically/acoustically verified |

The [feasibility and design notes](docs/DESIGN.md) compare launch-time patches,
disk patches, replacement drivers, a TSR and a 386 V86 monitor. Research includes
[Tand-Em](research/SOURCES.md). A universal real-mode TSR is not the chosen design.

## Features

- Exact SHA256 verification of every original demo file before preparing a copy.
- Separate output directory and patch log; original files stay untouched.
- DOS launcher with VGA/MCGA BIOS detection and `/V` or `/M` manual override.
- Runtime length/CRC checks of the patched interpreter and graphics overlay.
- BIOS font-pointer and text-window adjustments for mode 13h.
- Original RGBI palette, including brown; dirty rectangles from AGI's own renderer.
- BIOS mode, page, cursor and selected interrupt/font vectors restored after EXEC.
- DOS packed-graphics self-test and benchmark with raw results in `tests/results/`.

## Quick Start

The new DOS binaries are included in [bin/](bin/). For the graphics self-test,
copy `TGEBENCH.COM` to a DOS disk and run `TGEBENCH`. Original Sierra files,
DOS boot images, BIOS ROMs and development runtimes are not included.

To run the Space Quest example, obtain the exact original
[Sierra AGI Demo Pack 5 ZIP](https://www.dosgamesarchive.com/file/sierra-agi-demo-pack-5/demopac5)
and extract its files into `research/demo5-original/`. That local directory is
excluded from Git. On a modern PC with Python 3.10 or later, prepare a separate
copy from the project directory:

```text
python tools/prepare.py research/demo5-original run/DEMO5
```

Copy the contents of `run/DEMO5` to a DOS disk, enter that directory, and run:

```text
TGE
```

Press 1 to select Space Quest, wait for the highlight to redraw, then press F9.
For emulator automation, `tests/autodemo.asm` builds an optional **test fixture**
that selects Space Quest after about 90 seconds and queues F9 three seconds
later. Ordinary use is `TGE`. See the [portable test setup](tests/configs/README.md).

Requirements: a VGA/MCGA PC, 640 KB test target, DOS, and the exact original demo
files. For original sound, configure PicoMEM's Tandy PSG at C0h. Sound hardware
is not detected or required to display graphics.

### Build

Install NASM and Python 3.10 or later on the development PC and put both on
`PATH`. From PowerShell in this project:

```text
.\BUILD.PS1
```

This creates `bin/TGE.COM`, `bin/AGI2425.OVL` and `bin/TGEBENCH.COM`. NASM 3.01
and Python 3.13.1 were used. The build uses pinned profile data and does not
require the original game files. Use `-Nasm` and `-Python` to select other tool
paths. No compiler or Python is required on the DOS PC.

### Prepare another copy

Obtain the original public [Sierra AGI Demo Pack 5 ZIP](https://www.dosgamesarchive.com/file/sierra-agi-demo-pack-5/demopac5),
extract it, then run the host-side preparer. The output must be a new, separate
directory inside this project:

```text
python tools/prepare.py research/demo5-original run/ANOTHER
```

An unsupported file or version causes an error before an output copy is created.
Do not substitute an overlay from another AGI version. Start from the game
directory so Sierra's original loader can find its files.

## Usage Examples

```text
TGE
TGE /M
TGE /V -t
TGE /?
TGEBENCH
TGEBENCH /B > BENCH.TXT
```

`/M` and `/V` override adapter detection; they do not add missing hardware.
Remaining game arguments retain their bytes, including internal spaces. Leading
separator spaces are removed. Sierra's graphics/identity switches are overridden
by this exact profile so that they cannot select an incompatible overlay.
Child exit codes are returned to DOS. Missing or changed critical files and
EXEC failures return errorlevel 1.

## Files, Controls and Restoration

| File | Purpose |
|---|---|
| `profiles/demo5.json` | Original file hashes and exact interpreter patch bytes |
| `run/DEMO5/PATCHLOG.JSON` | Original hashes, patched hashes and restoration note |
| `bin/AGI2425.OVL` | New 512-byte overlay, installed as `JR_GRAF.OVL` in a prepared copy |
| `README.TXT` | DOS-readable CP437 documentation; `æ` is byte 91h |

`TGEBENCH` pauses for a key after each source mode; any argument enables the
unattended benchmark. It measures 32 full conversions per mode using BIOS ticks.
There are no environment variables or added game hotkeys. Optional screenshot
hotkeys and sound-port redirection to 1E0h/2C0h are not implemented.

To restore the game, use the untouched original directory. The patcher never
overwrites it and never requires a replacement original. Discarding the separate
prepared copy completely undoes the disk patch.

## Technical Notes

Mode 13h works on MCGA without EGA bitplanes, VGA sequencer tricks, Mode X or
extra hardware display pages. This implementation uses BIOS mode initialization,
A000h linear writes, and DAC ports 3C8h/3C9h. It does not use the VGA pixel mask.

The AGI profile converts before the original driver would pack pixels into Tandy
VRAM. The independent `packed.inc` library handles already-packed banked screens
for future profiles. Both preserve all 16 colour indices; neither reduces art to
four CGA colours. [DESIGN.md](docs/DESIGN.md) gives the memory formulas, ABI,
identity checks, translated operations and page limitations.

The host remains at its standard approximately 70 Hz in mode 13h. No new retrace
waits or PIT programming are added. Visual animation has been observed; numerical
gameplay-speed and sound-timing equivalence have **not** been established.

Full packed conversion is expensive: measured baselines are about 215/173 ms per
320/160 source frame on the emulated 12.5 MHz 286 VGA system and 335/240 ms on
the emulated 8 MHz 8086 MCGA system. These are synthetic full-frame figures,
not AGI frame rates. AGI uses smaller dirty rectangles and avoids the packed
intermediate. See [test results](tests/RESULTS.md).

Known limits include the non-interactive target, one pinned interpreter,
unsupported CRTC screen shake, unverified text scrolling, no generalized
palette-register interception, no hardware page-flip translation, no PCjr
identity profile, and no physical-hardware verification. The selected Tandy
driver uses a fixed palette and one display page. Do not infer support for
other games, versions, raster effects or direct-hardware engines.

### Source and Binary Package

After building, generate the DOS README copies and a clean distribution ZIP:

```text
python tools/finalize.py
```

The output is `dist/TGE-0.1-concept-demo.zip`, containing project code, DOS
binaries, documentation, portable test configurations and selected test
evidence. Packaging works without original game files, DOS, ROMs or local
development runtimes. Those files and raw research downloads stay local.
Existing archives are preserved; choose another filename with `--output`
when packaging again. `--verify-demo` additionally checks local original and
prepared demo files and refreshes the compatibility fingerprints.

## Project Layout

| Path | Contents |
|---|---|
| `src/` | 8086 launcher, overlay, packed converter, palette and benchmark |
| `bin/` | DOS-ready binaries |
| `profiles/` | Compatibility fingerprints and patches |
| `tools/` | Build metadata, preparer, floppy builder and test helpers |
| `docs/` | Design, compatibility and extension instructions |
| `research/` | Evidence ledger; downloaded originals and research dumps stay local |
| `tests/` | Assembly tests, portable 86Box templates and selected recorded results |
| `run/DEMO5/` | Prepared demo copy, generated locally and excluded from Git |
| `dist/` | Generated source/binary ZIP, excluded from Git |
| `requirements-dev.txt` | Pinned development test dependency |

## Screenshots

Earlier `r*` screenshots include development failures and are not release proof.
The final results page identifies the current validated captures.

![MCGA Space Quest demonstration](tests/screenshots/READY-MCGA-PLAY.png)

The current capture shows original 16-colour Space Quest artwork on an
emulated PS/2 Model 30 MCGA.

## Testing

Read [RESULTS.md](tests/RESULTS.md) and [COMPATIBILITY.md](docs/COMPATIBILITY.md)
for exact checksums and distinctions between CPU simulation, adapter emulation
and physical testing. Build first and place the unchanged, exact demo files in
`research/demo5-original/` as described above; the tests read its original `AGI`
interpreter. Install the pinned Unicorn dependency on the development PC:

```text
python -m pip install -r requirements-dev.txt
python tests/test_asm.py
python tests/test_launcher.py
```

The test programs can also use the project-local `tools/vendor` installation.
Pixel oracles check every output byte, bank boundaries, nonzero page bases,
priority-nibble removal, odd rectangles, fills and the VRAM tail guard.
The [86Box setup notes](tests/configs/README.md) explain the portable machine
templates and the original DOS/ROM files needed for adapter testing.

For a new game, begin with [ADDING-GAMES.md](docs/ADDING-GAMES.md). Full interactive
game testing requires the author's original game files; none was supplied for
this session. DOSBox is installed but no DOSBox test result is claimed.

## Credits, License and Contributing

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code**.
New project code is under the [MIT license](LICENSE). Sierra game/interpreter
files, IBM ROMs, DOS system files and development dependencies retain their
original ownership and terms; they are not covered by that license. No original
game source or preserved release was edited in place.

Thanks to Sierra, Vincent Joguin's Tand-Em work, IBM and Tandy technical
documentation, and the NASM, Unicorn and 86Box projects. Research also consulted
Retro Erik's existing AGI overlay reference without modifying that project.

Contributions should identify an exact original version, provide hashes and
before/after test evidence, and keep game assets out of source releases.
[Retro Erik on YouTube](https://www.youtube.com/@RetroErik).
