# DOS Utilities and Programs

A collection of DOS programs, Windows companion tools, and startup configurations created by **Dag Erik Hagesæter / Retro Erik**.

[YouTube: Retro Hardware and Software](https://www.youtube.com/@RetroErik)

![Platform](https://img.shields.io/badge/Platform-MS--DOS-blue)
![Language](https://img.shields.io/badge/Environment-DOS-orange)

## Downloads

Download a ready-to-run file for your platform. No assembler or development
tools are needed to run these programs.

| Program | Version | Platform | Download | Notes |
|---------|---------|----------|----------|---------------|
| DES | 1.3 (8086 fix) | DOS, 8086/8088 or later | [DES.COM](https://raw.githubusercontent.com/RetroErik/DOSUtil/main/DES/DES.COM) | [PC1 test](DES/README.md#testing) |
| DEDIT | 1.0 (8086 fix) | DOS 2.0+, 8086/8088 or later, 80-column text | [DEDIT.COM](https://raw.githubusercontent.com/RetroErik/DOSUtil/main/DEDIT/DEDIT.COM) | [PC1 test](DEDIT/README.md#testing) |
| Description Edit for Windows | 1.0.7 | Windows 11 x64 | [DescriptionEditForWindows-1.0.7-win-x64.zip](https://github.com/RetroErik/DOSUtil/releases/download/description-edit-v1.0.7/DescriptionEditForWindows-1.0.7-win-x64.zip) | [Windows editor 1.0.7](https://github.com/RetroErik/DOSUtil/releases/tag/description-edit-v1.0.7) |
| XGA Demos floppy image (hardware fix) | 2026-12-05 revision c | IBM PS/2 with MCA XGA, or 86Box; bootable 1.44 MB floppy image | [XGA-Demos-HwFix_2026-12-05c.img](https://github.com/RetroErik/DOSUtil/releases/download/xga-demos-hwfix-2026-12-05c/XGA-Demos-HwFix_2026-12-05c.img) | [Revision c release notes](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-05c) |

Both DOS utilities were confirmed working on an **Olivetti PC1 with a NEC V40**.
Copy the `.COM` files above directly to your DOS machine. The original DES 1.3
and DEDIT 1.0 release ZIPs contain builds that require a 386 or later.

Mount the XGA floppy image as drive A: in 86Box or write it to a 1.44 MB floppy.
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
| [`Tandy Gfx Emu/`](Tandy%20Gfx%20Emu/) | Conceptual Tandy-to-VGA/MCGA graphics demo; one exact Sierra demo tested in 86Box |
| [`XGA/xga-demo/`](XGA/xga-demo/) | Bootable MCA XGA graphics demos, including XGADEMO's CGA port with raster bars, panorama, and animated-ball tests; [`XGA/`](XGA/README.md) also holds research notes |

See the [DES README](DES/README.md) for build instructions, usage, features, and testing information.

See the [Description Edit for Windows README](Description%20Edit%20for%20Windows/README.md) for installation, portable use, network-drive support, and release packaging.

See the [QuitKey README](QUITKEY/README.md) for how it works, usage, and game compatibility notes.

See the [PicoMEM startup files README](PicoMEM/README.md) for installation instructions, boot profiles, memory configuration, CD-ROM support, and required utilities.

## XGA Demo

The XGA demo project contains bootable 640 × 480, 256-color graphics demos for
IBM PS/2 systems with MCA XGA. It compares hardware panning, BitBLT, and CPU
copying, and includes animated-ball effects and a graphics load test.
**[Get the current bootable floppy image (revision c)](XGA/xga-demo/README.md#download-the-floppy-image)**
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

## Tandy Gfx Emu

[Tandy Gfx Emu](Tandy%20Gfx%20Emu/README.md) is a conceptual demo investigating
whether native Tandy graphics can run on VGA/MCGA PCs using game-specific
patches and a replacement graphics driver. The tested example is the Space
Quest sequence in Sierra AGI Demo Pack 5. It is not a universal compatibility
tool or verified support for a full retail game. Source, DOS binaries,
research notes and emulator test results are included.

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
