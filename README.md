# DOS Utilities and Programs

A collection of DOS programs, Windows companion tools, and startup configurations created by **Dag Erik Hagesæter / Retro Erik**.

[YouTube: Retro Hardware and Software](https://www.youtube.com/@RetroErik)

![Platform](https://img.shields.io/badge/Platform-MS--DOS-blue)
![Language](https://img.shields.io/badge/Environment-DOS-orange)

## Downloads

Download a ready-to-run package for your platform. No assembler or development
tools are needed to run these releases.

| Program | Version | Platform | Download | Release notes |
|---------|---------|----------|----------|---------------|
| DES | 1.3 | DOS, 8086/8088 or later | [DES-1.3-DOS.zip](https://github.com/RetroErik/DOSUtil/releases/download/des-v1.3/DES-1.3-DOS.zip) | [DES 1.3](https://github.com/RetroErik/DOSUtil/releases/tag/des-v1.3) |
| DEDIT | 1.0 | DOS 2.0+, 8086/8088, 80-column text | [DEDIT-1.0-DOS.zip](https://github.com/RetroErik/DOSUtil/releases/download/dedit-v1.0/DEDIT-1.0-DOS.zip) | [DEDIT 1.0](https://github.com/RetroErik/DOSUtil/releases/tag/dedit-v1.0) |
| Description Edit for Windows | 1.0.7 | Windows 11 x64 | [DescriptionEditForWindows-1.0.7-win-x64.zip](https://github.com/RetroErik/DOSUtil/releases/download/description-edit-v1.0.7/DescriptionEditForWindows-1.0.7-win-x64.zip) | [Windows editor 1.0.7](https://github.com/RetroErik/DOSUtil/releases/tag/description-edit-v1.0.7) |
| XGA Demos floppy image (hardware fix) | 2026-12-04 | IBM PS/2 with MCA XGA-1, or 86Box; bootable 1.44 MB floppy image | [XGA-Demos-HwFix-Starless_2026-12-04.img](https://github.com/RetroErik/DOSUtil/releases/download/xga-demos-hwfix-2026-12-04/XGA-Demos-HwFix-Starless_2026-12-04.img) | [XGA Demos floppy image](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-04) |

The DOS ZIPs contain the program, `README.TXT`, and `LICENSE.TXT`. Extract them
before running. The text files use DOS code page 437. The XGA demos are a raw
floppy image: mount it as drive A: in 86Box or write it to a 1.44 MB floppy.
GitHub's separate **Source code** downloads contain the repository sources.

Browse [all releases](https://github.com/RetroErik/DOSUtil/releases) for older
versions. QuitKey, XGA demos, and PicoMEM configurations are documented below;
they are not included in the DES or DEDIT packages.

## Contents

So far, this repository contains DOS directory tools, a modern Windows description editor, a hotkey force-quit TSR, XGA graphics demos, and the startup files for a PicoMEM-based DOS system:

| Directory | Description |
|-----------|-------------|
| [`DES/`](DES/) | DES, a fast DOS directory utility with 4DOS-compatible descriptions and colors |
| [`DEDIT/`](DEDIT/) | DEDIT, a full-screen editor for 4DOS-compatible `DESCRIPT.ION` files |
| [`Description Edit for Windows/`](Description%20Edit%20for%20Windows/) | A WinUI 3 editor and file browser for `DESCRIPT.ION` files on Windows 11 x64 |
| [`QUITKEY/`](QUITKEY/) | QuitKey, a TSR that force-quits DOS games with no exit option via a hotkey |
| [`PicoMEM/`](PicoMEM/) | `AUTOEXEC.BAT`, `CONFIG.SYS`, and documentation for selectable PicoMEM DOS startup profiles |
| [`XGA/xga-demo/`](XGA/xga-demo/) | Bootable MCA XGA graphics demos, including XGADEMO's CGA port with raster bars, panorama, and animated-ball tests; [`XGA/`](XGA/README.md) also holds research notes |

See the [DES README](DES/README.md) for build instructions, usage, features, and testing information.

See the [Description Edit for Windows README](Description%20Edit%20for%20Windows/README.md) for installation, portable use, network-drive support, and release packaging.

See the [QuitKey README](QUITKEY/README.md) for how it works, usage, and game compatibility notes.

See the [PicoMEM startup files README](PicoMEM/README.md) for installation instructions, boot profiles, memory configuration, CD-ROM support, and required utilities.

## XGA Demo

The XGA demo project contains bootable 640 × 480, 256-color graphics demos for
IBM PS/2 systems with MCA XGA. It compares hardware panning, BitBLT, and CPU
copying, and includes animated-ball effects and a graphics load test.
**[Download the bootable floppy image](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-04)**
to run the demos without building anything. See the
[XGA demo README](XGA/xga-demo/README.md) for build instructions, controls, and
86Box setup notes.

**XGADEMO** ports the CGA TCB demo to XGA with moving raster bars, two scrollers,
and PC-speaker music. The XGA cannot change a background colour per scanline as
the CGA does, so the hardware-fix release animates the bars through palette
updates and leaves out the starfield; the
[raster bar explanation](XGA/xga-demo/README.md#how-the-xgademo-raster-bars-work)
has the details. See the [86Box screenshot](XGA/xga-demo/Screenshots/XGADEMO.png)
and [video](XGA/xga-demo/Screenshots/XGADEMO.mp4) of an earlier build, plus the
[XGADEMO build and disk instructions](XGA/xga-demo/README.md).

## DES

[DES (Description Enhanced System)](DES/) is a small, fast DOS directory utility and a practical replacement for the DOS/4DOS `DIR` command. It supports 4DOS-compatible `DESCRIPT.ION` file descriptions, `COLORDIR` colors, alphabetical sorting, pagination, and redirected output.

[DEDIT](DEDIT/) is DES's full-screen companion editor. It merges the real
directory contents with `DESCRIPT.ION`, visibly marks stale entries, uses
`COLORDIR` colors, and saves through a temporary file with a backup.

Open the [DES project documentation](DES/README.md) for build instructions, usage examples, technical notes, and test information.

## Description Edit for Windows

[Description Edit for Windows](Description%20Edit%20for%20Windows/) is the modern WinUI 3 companion to DES and DEDIT. It edits descriptions for both folders and files, supports Unicode and network shares, removes stale `MISSING` entries, preserves backups, and can associate `.ION` files with the application.

Windows users can install it from the self-contained x64 release ZIP or run it as a portable application. Open the [project documentation](Description%20Edit%20for%20Windows/README.md) for installation and usage instructions.

## QuitKey

[QuitKey](QUITKEY/) is a small DOS TSR for old games that have no way to quit back to DOS. Once installed, pressing Ctrl+Alt+Q or F12 force-quits whatever program is currently running and returns straight to DOS, as if it had exited normally.

Open the [QuitKey project documentation](QUITKEY/README.md) for how it works, usage, limitations, and which kinds of games it tends to work with.

## Other Repositories

Related DOS utilities, graphics programs, and demos are available in these repositories:

| Repository | Description |
|------------|-------------|
| [CGA-Composite-to-VGA](https://github.com/RetroErik/CGA-Composite-to-VGA) | A DOS TSR that gives CGA composite games 16 colors on many VGA systems |
| [PalSwap](https://github.com/RetroErik/PalSwap) | `PalSwap` and `PalSwapT`, programs that set the CGA palette to any color from the EGA (64) or VGA (256) palette |
| [Plantronics-BMP-Viewer](https://github.com/RetroErik/Plantronics-BMP-Viewer) | A BMP image viewer for Plantronics graphics cards; supports uncompressed 320x200, 16-color BMP files |
| [Boing-Plantronics](https://github.com/RetroErik/Boing-Plantronics) | An Amiga Boing ball demo written in assembly for PC and Plantronics graphics |

## Project Status

This collection is growing. Additional DOS programs and configurations may be added over time.
