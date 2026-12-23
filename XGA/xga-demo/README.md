# XGA Demos

A bootable DOS graphics demo collection for an IBM PS/2 Model 55 SX with MCA
XGA-1. The combined disk includes `XDEMO2` and `XGADEMO`. The
panorama programs display `assets/Dreams.bmp` at 640 × 480 in 256 colors and
compare three ways to move a viewport. `XBALLS.COM` adds seven animation and
BitBLT stress effects. `XVECTOR.COM` adds XGA line drawing, Area Fill tests,
and masked mesh filling

## Download the Floppy Image

**[Download XGA-Demos-HwFix_2026-12-05c.img (1.44 MB)](https://github.com/RetroErik/DOSUtil/releases/download/xga-demos-hwfix-2026-12-05c/XGA-Demos-HwFix_2026-12-05c.img)** · [Revision c release notes](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-05c)
This is the recommended disk for real PS/2 hardware, systems with 16 MB RAM,
and 86Box. Mount it as drive A: in 86Box, or write it to a 1.44 MB floppy.
Revision **c** starts `XVECTOR` mode 5 with live rendering. Press `R` to try
the cached ball, and `R` again to return to live rendering. The disk boots
DOS, starts `XBALLS`, and runs `DES` after `Esc`.

| Image | Use it when | File |
| --- | --- | --- |
| Hardware fix (recommended) | Real PS/2 hardware, any amount of RAM, or 86Box; includes the aperture fix | [`bin/v2-hw-fix-cleanup/`](bin/v2-hw-fix-cleanup/XGA-Demos-HwFix_2026-12-05c.img) |
| Aperture fix | The V2 disk exits with an XGA aperture message | [`bin/v2-aperture-fix/`](bin/v2-aperture-fix/XGA-Demos-ApertureFix_2026-11-29.img) |
| V2 original | 86Box with an enabled XGA memory aperture in POS | [`bin/v2/`](bin/v2/XGA-Demos_2026-10-01.img) |

See [Aperture Fix Version](#aperture-fix-version) and
[Hardware Fix Version](#hardware-fix-version) for what each disk changes.

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code** ·
[Retro Erik on YouTube](https://www.youtube.com/@RetroErik)

![Platform](https://img.shields.io/badge/Platform-MS--DOS-blue)
![CPU](https://img.shields.io/badge/CPU-80386-green)
![Language](https://img.shields.io/badge/Language-NASM%20assembly-orange)
[![License: CC BY-NC 4.0](https://img.shields.io/badge/License-CC%20BY--NC%204.0-green)](https://creativecommons.org/licenses/by-nc/4.0/)

## Overview

The project compares XGA display panning (`XGAPAN`), XGA BitBLT copying
(`DBLIT`), and CPU copying (`DCPU`) of the same 640 × 480 viewport. Their
verified movement is a simple back-and-forth pan calculated each loop.
`XBALLS` is a separate V2 program for animated balls, a 3D-style orbit, a
Norwegian flag, a swimming fish, and copy-count stress tests.

| Program | Version | Work per frame | Purpose |
| --- | --- | --- | --- |
| `XGAPAN.COM` | V2 (`DREAMS.COM` in V1) | Changes the XGA display start address | Pans without copying the viewport |
| `DBLIT.COM` | V1, V2 | XGA BitBLT copies 640 × 480 pixels within VRAM | Compares hardware copying speed |
| `DCPU.COM` | V1, V2 | CPU moves banked VRAM through a RAM row buffer | Comparison without BitBLT |
| `XBALLS.COM` | V2 | XGA fills and masked copies of 7–2048 objects | Animation effects and stress testing |
| `XVECTOR.COM` | V2 | CPU projection plus XGA line drawing, Area Fill, and masked BitBlt | Rotating cube, octahedron, torus, Boing Ball, crystal, and polygon stress; cached Boing option in the hardware-fix build |
| `XDEMO2.COM` | V2 | XGA masked BitBlt, lines, and sprite HUD | Waving XGA title, flying stars, rotating solid, and scroller |
| `XGADEMO.COM` | V2 | XGA fills (palette raster bars in the hardware-fix build) and masked BitBLT | CGADEMO5 logo, raster waves, scroller, and PC-speaker score |
| `XGAPRIM.COM` | Utility | Shows XGA display status, selects the XGA adapter for VGA output with `X`, or returns to the onboard VGA with `V`; `T` probes whether the onboard VGA still decodes; `/Q` hides the success message | Status is read only; `X` and `V` switch the active VGA display without a reboot |
| `XGAPRIM.SYS` | Device driver | The same selector run from `CONFIG.SYS`, for example `DEVICE=XGAPRIM.SYS X /Q` | Keeps a 96-byte header resident; confirmed on the 55 SX |

**Version 1** is preserved in [`versions/v1/`](versions/v1/), including
source, artwork, COM files, `DREAMS.DAT`, build scripts, and the disk images
from 20:00:09 and 20:35:22 on September 26, 2026. The user tested
`versions/v1/bin/dreams_xga_20260926_203522.img` in 86Box; it boots `DBLIT`.
The preserved V1 release is not edited during V2 development.

**Version 2** is maintained here. The panorama programs now load compressed
`DREAMS.DAT` data; V1 still uses the original uncompressed file. New COM files
and disk images are placed in `bin/v2/`. The first V2 panorama disk was
confirmed to boot DOS and run `DBLIT` in 86Box; that older image is no
longer in the working tree. The combined collection is available in `bin/v2/`.

## Features

- Three panorama methods use the same image and show FPS.
- First-load progress and a VRAM marker allow later runs to reuse cached art.
- `XGAPAN` and `DBLIT` can wait for vertical sync.
- `XBALLS` provides seven effects, speed and density controls, a gradient, and
  FPS, CPU time, and wait time in an XGA hardware sprite.
- `XVECTOR` rotates a wireframe cube, filled octahedron, filled torus, and
  faceted crystal, renders an XGA Boing Ball, and stresses Area Fill with moving triangles.
  Its hardware-fix build offers a cached Boing Ball for comparison.
- `XDEMO2` combines the BOB title, starfield, rotating octahedron, and scroller.
- `XGADEMO` ports the CGADEMO5 logo, raster bars, scrollers, and music to XGA.

## Quick Start

Configure 86Box as an IBM PS/2 Model 55 SX with built-in VGA
(`gfxcard = internal`), an XGA card, and working MCA settings from the IBM
Reference Disk. With `gfxcard = none`, the display was black from POST.
Reference Disk configuration cleared errors 162/163. XGA needs 1 MiB of VRAM.
The V2 disk also needs an enabled 1 MiB or 4 MiB memory aperture in POS; the
[aperture-fix](#aperture-fix-version) and
[hardware-fix](#hardware-fix-version) disks do not.

Mount the [hardware-fix disk](#download-the-floppy-image)
(`XGA-Demos-HwFix_2026-12-05c.img`) as drive A: in 86Box. Press `Esc`
if a demo starts automatically, then run
`XGAPAN`, `XBALLS`, `XDEMO2`, or another included demo from the A: prompt.
`XDEMO2` uses the XGA coprocessor for the waving three-color `XGA` BOB title, an
outward-accelerating star field, the tumbling filled octahedron, and the
bottom `Retro Erik - 2026` scroller. `1` toggles stars, `2` the title,
`3` the scroller, `V` vertical sync, and `Esc` returns to DOS. The octahedron
uses XGA masked copies from a 13 KB DOS-memory mask instead of Area Fill.
The bottom scroller uses one clipped masked copy per frame.
Its original thin strokes remain intact; XDEMO2 scales palette entries to
the XGA's 8-bit range for brighter title, solid, stars, and text.
`XDEMO2` is a tech demo for trying out XGA techniques, not a polished
release, and it may run slowly. On the 2026-12-05 disk, Dr. Zeissler found
that it works fine on his PS/2 Model 56 and runs about as fast as in 86Box.

`XGADEMO` needs an XGA card with 1 MiB VRAM, uses `XGAMASK.DAT` on the same
disk, and exits with `Esc`. In the hardware-fix build, `V` toggles vertical
sync, which starts on; the music advances once per frame, so it plays faster
with sync off.
It uses XGA 640 x 480 in 256 colors, not a VGA graphics mode. The upper
scroller keeps the original CGA ROM font and text; a cyan scroller below it
recounts XGA's VGA-compatible coprocessor and raster bars. In the hardware-fix
build, palette updates animate the bars. The scroller then credits the port to
GPT6-Sol. Both scrollers advance every frame for
consistent motion. The older releases show 64 stars flying out from behind
the logo. The hardware-fix cleanup build leaves them out. The older releases
copy each completed frame from a hidden VRAM page to the display; the
hardware-fix build composes the picture once and then copies only the two
scroller strips each frame.
The static footer, `ANOTHER FREEWARE BY THE CODEBLASTERS IN 1992!` with
`Ported to XGA by Retro Erik in 2026!` underneath, is drawn once at start.
The older releases redraw the raster bands with XGA fills every frame; the
hardware-fix build recolors them through the XGA palette instead. The XGA has
no CGA colour register to write in horizontal retrace, so the original method
cannot be copied (see [How the XGADEMO Raster Bars Work](#how-the-xgademo-raster-bars-work)).
Retro Erik confirmed the palette bars in 86Box on an earlier build that still
had the stars. On the Model 56, the starless 2026-12-04 build looked right
but was very slow. With the strip-only update on the 2026-12-05 disk,
Dr. Zeissler reported that XGADEMO runs at full speed.

For comparison, see the original [CGA Demo in 16 Colours running on an EuroPC -
CGA capture, using CGA2SCART Pro with a VGA 15Khz mod](https://www.youtube.com/watch?v=j8ChJX5PfVA).

To run the demos from a DOS prompt:

```text
A:\>XGAPAN
A:\>DBLIT
A:\>DCPU
A:\>XBALLS
A:\>XVECTOR
A:\>XDEMO2
A:\>XGADEMO
```

To show DOS on the XGA card's VGA output instead of the onboard VGA, run
`XGAPRIM X`; `XGAPRIM V` switches back. See
the [XGA card guide](../xga-card/README.md).

In `XGAPAN` and `DBLIT`, `S` toggles vertical sync waiting; the hardware-fix
build also accepts `V`, as the other demos do. Waiting starts off (on in the
hardware-fix build); an `S` (`V` in the hardware-fix build) after the FPS
number means it is enabled.
`XGAPAN` waits before changing
the display start address; `DBLIT` waits before copying the viewport.
The first load of `DREAMS.DAT`
shows progress. A marker in spare VRAM lets later runs skip the floppy read
while the image remains cached. A reboot or video mode change may require a
new load.

At startup, the panorama programs write small status files such as
`XGABOOT.TXT`, `XGADET.TXT`, `XGAMODE.TXT`, and `XGAOK.TXT` to the disk.
`XGAOK.TXT` confirms completion of the first BitBLT, not visual correctness.

## XGAPRIM Display Utility

`XGAPRIM` chooses which VGA output DOS uses on a PS/2 with onboard VGA and an
IBM XGA-1 or XGA-2. `XGAPRIM X` moves DOS to the XGA card's VGA output,
`XGAPRIM V` moves it back, and `XGAPRIM` alone prints a read-only status
report. `XGAPRIM.SYS` does the same from `CONFIG.SYS`:

```text
A:\>XGAPRIM X
DEVICE=C:\XGAPRIM.SYS X /Q
```

Its full documentation, together with installation notes, VESA drivers,
IBM's XGA software, and onboard VGA vs XGA benchmarks, is in the
[XGA card guide](../xga-card/README.md).
## Build

Python 3 and NASM on `PATH` are required. Run the commands in the
`xga-demo` directory. The generated tables in `src/` and the data in
`assets/` are part of the project, so a normal build needs no generators:

```text
python tools/build.py
python tools/build.py --disk
python tools/build.py --aperture-fix --disk
python tools/build.py --hw-fix --disk
```

`tools/build.py` assembles eight programs into `bin/v2/` with NASM
listings and copies `DREAMS.DAT`, `XBALLS.DAT`, and `XGAMASK.DAT` from
`assets/` beside them. `--disk` also makes the combined
boot disk `XGA-Demos_YYYY-MM-DD.img`, which starts `XBALLS`; `--output`
chooses another image name. `--aperture-fix` builds the
[aperture-fix version](#aperture-fix-version) into `bin/v2-aperture-fix/`.
`--hw-fix` builds the [hardware-fix version](#hardware-fix-version), which
includes the aperture fix, into `bin/v2-hw-fix/`.
`-D NAME[=VALUE]` adds a NASM define for a test build and requires
`--out-dir`, such as `--out-dir bin/test`. Git ignores `bin/test/` and all
`*.lst` listings.

To assemble one program by hand, run NASM in the `xga-demo` directory with
`-I src/`, because the sources include files from `src/` and `assets/`:

```text
nasm -f bin -I src/ src/xga_balls.asm -o bin/v2/XBALLS.COM -l bin/v2/XBALLS.lst
```

| Program | Source | NASM define |
| --- | --- | --- |
| `XGAPAN.COM` | `src/xga_dreams.asm` | None |
| `DBLIT.COM` | `src/xga_dreams.asm` | `-DPAN_STYLE=0` |
| `DCPU.COM` | `src/xga_dreams.asm` | `-DPAN_STYLE=2` |
| `XBALLS.COM` | `src/xga_balls.asm` | None |
| `XVECTOR.COM` | `src/xga_vector.asm` | None |
| `XDEMO2.COM` | `src/xdemo2.asm` | None |
| `XGADEMO.COM` | `src/xgademo.asm` | None |
| `XGAPRIM.COM` | `src/xga_primary.asm` | None |
| `XGAPRIM.SYS` | `src/xga_primary.asm` | `SYS` |
`XDEMO2` shows three separately colored dot-BOB letters spelling `XGA`,
animated as a wave above a rotating filled octahedron, with a fast star
field and a mixed-case bottom scroller. It includes `src/xga_vector.asm`.
The CPU generates positions and each frame's octahedron mask; the title
mask is generated at build time. The XGA draws the scene.

The first version, `XDEMO`, is obsolete. Its source `src/xdemo.asm` is kept,
but `build.py` no longer builds it and new disks no longer include it. It
still assembles to the preserved `bin/v2/XDEMO.COM` byte for byte. To build
it by hand into the Git-ignored `bin/test/` folder, create that folder first:

```text
nasm -f bin -I src/ src/xdemo.asm -o bin/test/XDEMO.COM
```

### Boot Disk

`tools/make_dreams_floppy.py` makes the boot disk, and `build.py --disk`
calls it for the combined collection. Run alone, it makes a timestamped
image such as `XGADEMO_YYYYMMDD_HHMMSS.img` in `bin/v2/`:

```text
python tools/make_dreams_floppy.py --program XBALLS --include-xgademo --include-des
python tools/make_dreams_floppy.py --program XDEMO2
```

By default it clones the archived V1 DOS 6.22 disk without modifying it.
Use `--source <path>` to select another bootable 1.44 MB DOS disk, and
`--program` to select the `AUTOEXEC.BAT` program. With `XBALLS`,
`AUTOEXEC.BAT` first prints `Press space to go to the next part of the demo.`
and runs `PAUSE`; with `--include-des`, it runs `DES` when the program exits.
`--include-xgademo` adds
`XDEMO2.COM`, `XGADEMO.COM`, and `XGAMASK.DAT` regardless of the selected
startup program. `--include-cgademo5` adds the original CGA program from
`assets/`; `build.py --disk` no longer adds it.
`--include-des` adds `DOS Utils/DES/DES.COM` and `assets/DESCRIPT.ION` to
the disk root. `BUILD.TXT` records the collection, build time, and selected
program. FAT timestamps come from the build time. The builder marks `IO.SYS`
and `MSDOS.SYS` hidden and system, and `COMMAND.COM`, `CONFIG.SYS`,
`AUTOEXEC.BAT`, and `DESCRIPT.ION` hidden, so `DIR` and `DES` list only the
demos; `DIR /A` and
`DES /A` still show them. DOS opens these files by name, which ignores the
hidden attribute, so the disk still boots. `--bin-dir` selects
another folder, relative to `xga-demo`, for the programs and the image, and
`--note` adds a line to `BUILD.TXT`. The disk builder reads the FAT files
back and checks that they match the built files byte for byte. The combined
disk still needs a boot test in 86Box; the individual demos have been
captured there.

Copy both `XBALLS.COM` and `XBALLS.DAT` to a DOS disk to run on a PS/2 with
MCA XGA-1 or XGA-2 and 1 MiB VRAM.

### Regenerating Assets

The generators in `tools/` write include files to `src/` and data to
`assets/`. Run one only after changing its art, mesh, or table, then run
`tools/build.py` again:

| Script | Writes | Needs |
| --- | --- | --- |
| `prepare_dreams.py` | `assets/DREAMS.DAT`, `assets/Dreams-XGA-preview.png`, `src/dreams_asset.inc` | Pillow, ImageMagick |
| `make_balls_assets.py` | `assets/XBALLS.DAT`, the ball bitmaps and masks in `assets/`, and six ball tables in `src/` | Python only |
| `build_dem7_fish.py` | `src/xga_morph_shapes.inc`, `src/xga_morph_palette.inc` | Pillow |
| `make_vector_torus.py`, `make_vector_boing.py`, `make_vector_crystal.py` | `src/xga_torus_mesh.inc`, `src/xga_boing_mesh.inc`, `src/xga_crystal_mesh.inc` | Python only |
| `make_vector_area_safety.py` | `src/xga_area_safety.inc`; run it after the mesh scripts | Python only |
| `make_xdemo_art.py` | `src/xdemo_art.inc` | Python only |
| `make_cgademo_assets.py` | `assets/CGADEMO5.COM`, `assets/XGAMASK.DAT`, `assets/xgademo_*.bin` | NASM, `CGADEMO.COM`, `CGADEMO5-NASM.asm` |
| `build_mode_table.py` | `src/xga_mode_640.inc` | `XGA/From Others/XGA Toolkit/XGAKIT.ASM` |
| `make_xga_fish.py`, `make_xga_bird.py`, `preview_new_balls.py` | Preview images in `assets/` | Pillow |

`prepare_dreams.py` reconverts `assets/Dreams.bmp`. It uses
`D:\ImageMagick-7.1.2-13-portable-Q16-x64\magick.exe` when available, or
`magick` from `PATH`; `--from-preview` reuses the existing preview instead.
Reconversion may change the image bytes and produce COM files different
from V1. The script requires each 4 KiB page to pack as one final
fixed-Huffman DEFLATE block. Python 3.15 for Windows uses zlib-ng, which
fails that check, so run it with a Python whose `zlib.ZLIB_VERSION` does
not mention zlib-ng.

`make_cgademo_assets.py` reads `CGADEMO.COM` and `CGADEMO5-NASM.asm` from
the `CGADEMO` folder beside `DOS Utils`. It extracts the TCB logo pixels
from `CGADEMO.COM` and the scroller text, music, and 252-frame raster
sequence from `CGADEMO5-NASM.asm`. It also assembles `CGADEMO5.COM` and
creates the 1-bit XGA mask included on the disk.

## XGA Vector Controls

| Key | Effect | Behavior |
| --- | --- | --- |
| `1` | Rotating wireframe cube | Eight CPU-projected vertices and twelve XGA-drawn edges; full 3D rotation |
| `2` | Solid octahedron | Eight CPU-rotated, depth-sorted triangle faces, each with its own XGA Area Fill |
| `3` | Moving polygon stress | 64 filled triangles initially; `+`/`-` doubles or halves the count from 8 to 512 |
| `4` | Filled torus | 128 mesh quads, depth sorted; about 60–67 front-facing quads filled per frame |
| `5` | XGA Boing Ball | Rotating checker sphere, bouncing motion, speaker chirp, surface shading, cached room grid, and floor shadow |
| `6` | Faceted crystal | 100 colored facets; approximately 40–50 face the camera at a time |
| `M` | Mesh fill method | In modes 4–6, switches between hybrid XGA Area Fill (default) and the proven RAM mask |
| `R` | Boing renderer | In mode 5 of the hardware-fix build, switches between live (default) and cached rendering |
| `Space` | Next demo | Cycles through modes 1–6 |
| `V` | Vertical sync | Toggles bounded retrace waiting; enabled at startup |
| `Esc` | Exit | Returns to DOS |

The vector HUD uses the same XGA hardware sprite and FPS, CPU, and WAIT
fields as `XBALLS`. `P` shows the selected triangle count in mode 3 and the number of quads actually
filled in the live mesh modes 4 and 5. Cached Boing mode shows `B 10` for its
nine shadow lines and one masked sprite blit. Press `R` to toggle cached/live
rendering. Use `V`
to disable vertical sync when measuring the maximum rate. These timings
include CPU command setup and XGA work in the selected environment.
An `A` after the polygon count means the hybrid Area Fill mode is selected;
without it, every mesh facet uses the RAM mask.

The Boing Ball adapts the separate `CGA Boing/CGABoing.asm` demo to XGA:
there are no CGA bank offsets, packed CGA pixels, or CPU frame-buffer copies.
The CPU transforms a checkered sphere and culls its back faces; depth sorting
is unnecessary for this convex ball. The XGA coprocessor fills its visible
quads with darker colors on the lower hemisphere, draws the floor shadow,
and copies the completed hidden page to the visible page with XGA BitBlt.
The room grid is drawn once into spare VRAM and restored with one XGA BitBlt
per frame. The ball uses a bounce lookup table and the PC speaker. The sound
routine preserves the position register so a left-wall impact cannot reverse
the ball a second time. Adjacent checker colors alternate at every longitude
segment. In hybrid mode, a precomputed table selects XGA Area Fill for quads
with a clean area boundary and the RAM mask with XGA masked BitBlt for the
others. Press `M` to use the confirmed RAM-mask path for every quad.

Mode 5 starts live: the sphere rotates one step every frame, without allocating
a ball cache. In the hardware-fix build, the first press of `R` pre-renders
32 poses into 400 KB of conventional DOS memory. Cached playback unpacks and
uploads the sprite and mask each frame through the 64 KB banked window, even
though it holds each pose for 16 frames. On Retro Erik's 86Box Model 55 SX,
cached playback showed 7.5 FPS and was slower than live rendering. Press `R`
again to return to live rendering. If the allocation fails, the ball stays live.

## XGA Balls Controls

| Key | Effect | Behavior |
| --- | --- | --- |
| `1` | Original ellipse orbit | One central ball and six equally sized pink satellites in the screen plane |
| `2` | Original sine snake | Thirteen pink 48 × 48 balls |
| `3` | Copy stress test | `+`/`-` doubles or halves 16–2048 copies of a 48 × 48 ball |
| `4` | Dense sine bands | `+`/`-` selects 32, 64, 128, or 256 distinct 24 × 24 balls; 128 is the default |
| `5` | Shaded bitmap balls in 3D positions | Central ball and six satellites on ±X, ±Y, and ±Z; `+`/`-` adjusts speed |
| `6` | Waving Norwegian flag | 792 colored 16 × 16 balls form a moving 33 × 24 grid |
| `7` | Swimming fish | 294 shaded balls in eight sizes and five colors; body and tail move in a wave |
| `Space` | Next effect | Cycles through all seven effects |
| `T` | Masking | Toggles the one-bit copy mask in modes 1–4 |
| `G` | Gradient | Toggles a dark gradient; modes 5–7 otherwise use a dark teal background |
| `V` | Vertical sync | Toggles retrace waiting; enabled at startup |
| `Esc` | Exit | Returns to DOS |

The hardware sprite in the upper-left corner shows `FPS`, `B` (ball copies
per frame), `CPU`, and `WAIT`. Mode 5 replaces `B` with `S` (speed level).
A trailing `V` indicates that vertical sync waiting is enabled. `CPU` and
`WAIT` are **milliseconds per frame**, displayed to one decimal place.
`WAIT` counts time spent polling for XGA coprocessor completion and vertical
retrace. `CPU` is the rest of the frame time, including command submission,
calculations, and HUD work. It is not operating-system CPU utilization or
isolated blitter occupancy. The averages use at least 36 BIOS ticks (about
two seconds); a latched PIT counter measures explicit waits. The display caps
each value at 999.9.

Mode 5 starts at `S0004`. Speed levels `S0001`–`S0006` each double the
rotation speed. At 60 completed FPS, one turn takes approximately 136, 68,
34, 17, 8.5, or 4.3 seconds respectively. Actual time follows the measured
FPS, so disabling vertical sync can make the rotation faster.

## Performance and Technical Notes

In mode 3, the first 256 copies fill a 16 × 16 grid. Higher counts redraw
the same grid; `B2048` means 2048 BitBLT commands, not 2048 distinct visible
balls. Mode 4 uses 32 balls per sine band, giving one, two, four, or eight
bands. Four color variants help separate the bands.

The 128 small balls in mode 4 account for 73,728 source pixels per frame,
versus 589,824 for 256 copies of the 48 × 48 ball in mode 3. Command setup
and coordinate calculations add CPU work. A black mode-3 frame also fills
307,200 screen pixels; with 7, 13, 256, and 2048 large-ball copies, the
fill-plus-copy pixel totals are 323,328, 337,152, 897,024, and 5,025,792.
These are workload counts, not measured speeds.

For a capacity test, select `3`, press `V` to remove the `V` indicator, and
increase `B` until FPS drops. With vertical sync enabled, check how many
copies still meet the display refresh rate. Repeat on a physical 55sx;
86Box figures describe the emulator. The animation loop uses an integer sine
table and no floating point calculations.

The original 48 × 48 balls have 16 palette colors. With `T` enabled, an XGA
one-bit pattern map copies pixels where the mask is 1 and preserves the
background where it is 0. The ball bitmap is 2,304 bytes and its mask is
288 bytes. They are loaded into VRAM once, after two 307,200-byte screen
pages. Modes 5 and 6 draw into the hidden page and present the completed
frame with one VRAM-to-VRAM BitBLT. The mode-5 art is generated into the
196,608-byte `XBALLS.DAT` file with two 4-bit palette indices per byte on
full bitmap pages. On the first entry to mode 5, a visible progress bar
tracks the 86 pages as they expand into XGA banks 9–14; subsequent mode
changes reuse the cached art until the program exits. The loader reads up
to 16 KiB at a time (13 data reads plus an EOF check), without changing
the DAT format or artwork. The other modes start
without reading `XBALLS.DAT`;
the flag assets start in bank 15, and mode 7 generates its bitmaps and masks
there on first entry.
The 3D position table stays in the COM
file in system memory. The program shares XGA detection, 640 × 480 setup,
and coprocessor timeout handling with `xga_dreams.asm`.

In mode 5, six satellites are **shaded bitmap balls** in projected 3D
positions. A generated table has 512 depth-sorted positions. Sixteen
diameters from 80 to 184 pixels retain the 8-pixel steps except for new
148- and 172-pixel intermediate balls. The two intermediate masks and
bitmaps use byte-aligned 152- and 176-pixel canvases. Z-size transitions
remain discrete elsewhere. The CPU interpolates screen
coordinates with integer arithmetic between table positions. All seven
balls use the original pink 16-color shading from modes 1–3; a solid one-bit
mask preserves the background outside each ball. A hidden page removes the
flash caused by clearing the visible page. A full-page present may still
show tearing with `V` off. The previous 14-size bitmap version rendered
correctly in 86Box. The 16-size artwork looked good in 86Box before this
read-batching experiment. Retro Erik then confirmed in 86Box that batching
made loading clearly faster than the previous roughly 20-second load.

In mode 6, the flag has a 22:16 ratio and a blue cross with a white border on
red. Three color variants of the 16 × 16 bitmap share one circular mask. A
sine wave displaces columns increasingly toward the free edge. Each frame
uses 792 masked BitBLTs, a fill, and a full-page present. The user observed
59.6 FPS with vertical sync enabled in 86Box: `CPU:016.3` and `WAIT:000.4`
mean approximately 16.3 ms outside explicit waits and 0.4 ms in them per
frame. The complete frame takes about 16.8 ms (1000 / 59.6); the small
difference from the displayed sum is rounding and timing-window resolution.
Emulated XGA work may execute during CPU command submission, so these
numbers do not isolate the hardware blitter or predict physical-card speed.

In mode 7, one left-facing fish uses 294 balls with eight diameters from
8 to 36 pixels and five color families. The head and eye stay nearly still;
an increasing sine displacement moves the body and forked tail as it swims
in place. The CPU generates eight masks and 40 shaded bitmap variants in
bank 15 on first entry. No mode-7 ball bitmaps or masks are stored on the
disk; the COM contains packed fish coordinates and five 10-shade palette
ramps. Subsequent visits reuse the generated VRAM art. Like modes 5 and 6,
mode 7 uses a hidden page and one full-page present per frame. The Python
preview below is reference artwork; the animated XGA rendering uses nine
visible shades per base color. Assembly and disk read-back passed, but the
swimming motion has not yet been measured in 86Box or on physical XGA.

The 86Box 6.0 build 9001 measurements below were reported by the user with
`V` **off**. Every frame includes a 640 × 480 screen fill. Calculated copies
per second are FPS multiplied by ball copies per frame.

| 48 × 48 copies/frame | FPS without VSYNC | Calculated copies/s |
| ---: | ---: | ---: |
| 256 | 200 | 51,200 |
| 512 | 103 | 52,736 |
| 1024 | 52 | 53,248 |
| 2048 | 26 | 53,248 |

| Distinct 24 × 24 balls/frame | FPS without VSYNC | Calculated copies/s |
| ---: | ---: | ---: |
| 128 | 337 | 43,136 |
| 256 | 170 | 43,520 |

These results correspond to roughly 51,000–53,000 large-ball copies or
43,000 small-ball copies per second in this emulator setup. They are derived
from HUD FPS, not isolated measurements of the blitter or a physical XGA-1.
Earlier sync settings were not recorded for the 60/30/20 FPS observations
at 256/1024/2048 large-ball copies.

## Builds and Test Status

Earlier dated XBALLS test disks have been removed from the working tree.
The combined disk linked in Quick Start is the available image. User
screenshots confirm the shaded bitmap balls in mode 5 and the fish's colors
in mode 7. The latest swimming animation was assembled and its boot disk
passed FAT12 read-back. On a physical Model 55 SX/XGA-1, mode 7 ran at 8 FPS
with vertical sync on; see the [Model 55 SX report](#model-55-sxxga-1-report).
To check it, run `XBALLS`, press `7`, observe
the moving tail, then switch to mode 5 and back to 7 with `5` and `7`.

The following software previews are reference art, not XGA captures.

![Preview of 128 balls in four dense sine bands](assets/xga_balls_dense_preview.png)

![Preview of the Norwegian flag made from 792 balls](assets/xga_balls_flag_preview.png)

![Python reference for the standalone mode-7 fish](assets/xga_standalone_fish_preview.png)

## Aperture Fix Version

Dr. Zeissler reported that the V2 disk does not work properly on his IBM
PS/2 Model 56 486SLC2 with 16 MB RAM, and that it works better with less RAM.

**Cause.** Every V2 program exits at startup unless POS shows an enabled
1 MB or 4 MB XGA memory aperture. The message is
`No XGA memory aperture in POS.`, or `No XGA 1 MB or 4 MB aperture in POS.`
in the panorama programs. A 16 MB Model 56 or 57 cannot enable either
aperture. The 1 MB aperture needs a free megabyte between 8 and 16 MB, which
the RAM fills. The 4 MB aperture lies above the 16 MB that a 386SX- or
486SLC-class system can address. With less RAM, the Reference Disk can
enable the 1 MB aperture, so the demos start.

**Fix.** The programs never use those apertures. The CPU reaches VRAM
through the banked 64 KB window at A0000, and the XGA coprocessor addresses
VRAM at its Video Memory Base. IBM documents that address as valid whether
or not the 4 MB aperture is enabled. Assembling with `-DAPERTURE_FIX`
removes only the startup check, so each program is 10 bytes smaller and
otherwise unchanged. Without the define, the sources still produce the V2
binaries byte for byte.

**Files.** [`bin/v2-aperture-fix/`](bin/v2-aperture-fix/) contains the eight
fixed programs, copies of `DREAMS.DAT`, `XBALLS.DAT`,
`XGAMASK.DAT`, and `CGADEMO5.COM`, and the boot disk
[`XGA-Demos-ApertureFix_2026-11-29.img`](bin/v2-aperture-fix/XGA-Demos-ApertureFix_2026-11-29.img).
The disk holds the same files as the V2 disk and also starts `XBALLS`. Its
`BUILD.TXT` names the aperture fix, and it includes the current `DES.COM`.

Build it in the `xga-demo` directory:

```text
python tools/build.py --aperture-fix --disk
```

The new image is named after the build date, and its `BUILD.TXT` gets the
line `Aperture fix: no 1 MB or 4 MB XGA aperture required`.

**Testing in 86Box.** 86Box always enables an aperture: it turns on the
4 MB aperture whenever the 1 MB aperture is off, so it cannot reproduce the
fault. Add `-DSIMULATE_NO_APERTURE` to make a program treat both apertures
as disabled. With that define alone, a program should exit with the
aperture message, as on the 16 MB Model 56. With `-DAPERTURE_FIX` as well,
it should run normally. These commands build both test disks in the ignored
`bin/test/` folder, and `BUILD.TXT` lists the test define:

```text
python tools/build.py -D SIMULATE_NO_APERTURE --out-dir bin/test/v2 --disk
python tools/build.py --aperture-fix -D SIMULATE_NO_APERTURE --out-dir bin/test/fix --disk
```

**Status.** All eight default builds still match the V2 COM files byte for
byte. Listing comparisons show that each fixed program differs only by the
removed check. The `SIMULATE_NO_APERTURE` variants assemble, and the disk
passed FAT12 read-back. The user ran the fixed disk in 86Box with 4 MB RAM,
and it works. Because 86Box always reports an aperture, that run shows the
fix breaks nothing but cannot show that it cures the fault. The fixed disk
has not yet been run on a 16 MB Model 56 or 57.

## Hardware Fix Version

Dr. Zeissler later ran the demos on two real PS/2 machines, including the
Model 56. To enable an aperture, he replaced the two 8 MB modules that use
the Model 56's dual-channel feature with three 4 MB modules; the aperture is
now at 14 MB. Every demo ran at about 5–9 FPS, and some effects looked
wrong. IBM's own XGA-2 demo needs no aperture.

The hardware-fix version includes the aperture fix, so the 2 × 8 MB setup
should work again. It also fixes three faults that 86Box does not reproduce
and reduces the visible-page clear work in XBALLS effects 1, 2, and 4.

**Retrace wait.** The programs waited for vertical retrace on VGA Input
Status 1 (3DAh) bit 3. IBM's manual lists only the XGA's VGA and 132-column
text modes as responding to VGA I/O addresses, so in the 640 × 480 extended
mode the XGA does not drive that bit. Each wait then likely ran to its
65,535-read timeout of roughly 0.1 s, which alone would hold a demo at about
5–9 FPS. 86Box drives the bit from its XGA scanout. The fixed programs use
XGA Interrupt Status (21x5) bit 0, start of blanking, as IBM's `XGAKIT.ASM`
does: write 1 to clear it, then wait until the XGA sets it again. If the bit
does not clear at startup, as in 86Box, they use 3DAh instead. If neither
source answers within about 0.1 s, they stop waiting, so a missing retrace
costs one timeout instead of one per frame. XBALLS, XVECTOR, and
XDEMO2 start with vertical sync on. In the first hardware-fix build, XGADEMO
always waited, XGAPAN and DBLIT waited only when sync was toggled on, and
DCPU never waits; the cleanup build changes the first three (see **Vsync on
at start** below).

**XBALLS busy writes.** Modes 4 (dense sine bands) and 6 (Norwegian flag) set
the BitBLT source row while the previous ball could still be drawing. IBM's
manual says that register writes during a coprocessor operation can corrupt
it and are not permitted. 86Box finishes each BitBLT inside the command
write, so it never showed the fault. The fixed XBALLS waits for the
coprocessor first.

**XBALLS visible-page cleanup.** Effects 1, 2, and 4 previously cleared the
entire visible screen before drawing each frame. In the hardware-fix build,
they erase a bounded black rectangle around the previous animation: one fill
for orbit and snake, and one fill per dense band. This reduces the clear
work while keeping drawing on the visible page. Gradient mode, effect 3's
copy stress test, and changes between effects still use a full clear. This
is not page flipping and may not eliminate all tearing on real hardware.
Dr. Zeissler's second report showed exactly that; the 2026-12-05 disk adds
the [XBALLS page flip](#second-model-56-report).

**DBLIT busy polling and vsync key.** IBM's XGA programming guide (section
14.3) says each read of the Coprocessor Busy bit makes the coprocessor pause
its operation, and suggests checking the bit only once per 100 loop turns.
In the hardware-fix build, XGAPAN, DBLIT, and DCPU now run 100 `LOOP` turns,
which do not touch the XGA, between reads. DBLIT spends most of each frame
waiting for one 640 × 480 BitBLT, so it should gain most. Dr. Zeissler saw
DBLIT at 45–46 FPS with slight stutter. That rate does not divide the 60 Hz
refresh, so some images stay on screen for two refreshes. `V` now toggles
vertical sync in XGAPAN and DBLIT, as in the other demos (`S` still works).
With sync on, a copy longer than one refresh should give a steady 30 FPS.
86Box finishes each BitBLT inside the command write, so it cannot show
either effect.

**Vsync on at start.** In the cleanup build, XGAPAN, DBLIT, and XGADEMO
start with vertical sync on, like the other demos, and `V` turns it off.
Dr. Zeissler saw XGAPAN at 999.9 FPS because it panned without waiting,
too fast to follow. XGADEMO previously always waited and had no key. Its
music advances once per frame, so it plays faster with sync off. If no
retrace source is found, the programs stop waiting by themselves. DCPU
still has no vertical sync.

**XGADEMO palette raster bars.** The cleanup build writes the raster-band
indices to the hidden page once, then animates their colors by updating the
XGA palette instead of redrawing the colored bands every frame; see
[How the XGADEMO Raster Bars Work](#how-the-xgademo-raster-bars-work). Retro Erik
confirmed the palette bars in 86Box but saw dotted trails behind the stars.
The `Starless` image and later disks omit the starfield; the logo, both
scrollers, footer, and PC-speaker music are unchanged. A 253-frame
CPU-emulator test covered the full palette cycle and its wrap with no star
draws. On the Model 56 it ran correctly but very slowly; the 2026-12-05 disk
also stops redrawing the whole screen (see
[Second Model 56 Report](#second-model-56-report)).

**Faster DREAMS.DAT load.** XGAPAN, DBLIT, and DCPU share one image
loader. The old loader made 300 small DOS reads, a 2-byte page length and
then the page, and decoded the compressed pages with one subroutine call
per bit. The cleanup build reads the file in 24 KiB blocks, as XBALLS does,
and decodes with a 32-bit bit buffer and lookup tables. `DREAMS.DAT` is
unchanged. In a Unicorn CPU-emulator run of the real loader, DOS reads fell
from 300 to 18 and executed instructions from 53.2 million to 11.3 million.
The image matched the source CRC, and truncated or corrupted files were
still rejected. The load time in 86Box and on real hardware has not been
measured. After a complete load, later starts still skip loading while the
image stays cached in XGA memory.

**XDEMO2 page flip.** XDEMO2 drew each frame in a hidden page and then
copied all 640 × 480 bytes to the visible page with one BitBLT. Dr.
Zeissler measured XDEMO2 at 15–17 FPS, and DBLIT's 46 FPS for a similar
copy suggests that the copy alone takes about 22 ms of each frame. With
vertical sync on, the cleanup build instead shows the finished page by
changing the XGA display start, then draws the next frame in the page that
was visible. The new start is written before the retrace wait. On an XGA
that takes the start at the next frame, the switch cannot tear, and no
frame is drawn into a page while it is shown. With sync off, XDEMO2 returns
to the copy, because drawing into a page that might still be visible would
flicker. 86Box redraws only screen lines whose 4 KB VRAM page was written
during the last two refreshes, and a display-start change alone does not
force a redraw. Before each switch, XDEMO2 therefore rewrites one unchanged
byte in each 4 KB page of the new page through the 64 KB window, as XGAPAN
does after a pan. The flip saves time only on real hardware: 86Box finishes
each BitBLT inside the command write, so XDEMO2's slowness in 86Box comes
from its CPU work, which this change does not reduce. The 2026-12-04 disk
wrote the start in 86Box's 4-byte units, so on the Model 56 every second
frame showed old VRAM; see [Second Model 56 Report](#second-model-56-report).

**Sprite HUD.** The timing sprite was rewritten while it was displayed. IBM's
manual says the sprite must be turned off before any sprite-buffer access,
or the buffer contents will be corrupted. The fixed programs draw the HUD in
RAM, turn the sprite off, write the buffer in one `rep outsb` burst, and turn
the sprite on again, as Microsoft's Windows NT 4.0 XGA driver does. This
covers every program except XGADEMO, which has no sprite.

**Exit line.** After `Esc`, every fixed program except DCPU prints its
retrace source and the display start unit it used:

```text
Vsync source: XGA Interrupt Status register (21x5)
Vsync source: VGA Input Status port (3DAh)
Vsync source: none found, frames are not synchronized
Display start units: 8 bytes (IBM XGA)
Display start units: 4 bytes (86Box)
```

Real XGA hardware should print the first line and 8-byte units. 86Box stores
the value written to 21x5 instead of latching retrace, so it should print the
second line and 4-byte units.

**Files.** [`bin/v2-hw-fix/`](bin/v2-hw-fix/) preserves the original
hardware-fix build. The updated programs, runtime files, and boot disk are in
[`bin/v2-hw-fix-cleanup/`](bin/v2-hw-fix-cleanup/). The disk holds the
aperture-fix disk's files except the obsolete `XDEMO.COM` and the original
`CGADEMO5.COM`. Its `AUTOEXEC.BAT` prints a Space key hint,
waits for a key, starts `XBALLS`, and runs `DES` after `Esc`; the DOS boot
files are hidden. Build it in the
`xga-demo` directory:

```text
python tools/build.py --hw-fix --disk --out-dir bin/v2-hw-fix-cleanup --output XGA-Demos-HwFix_2026-12-05c.img
```

`--hw-fix` defines `APERTURE_FIX` and `HW_FIX`. `BUILD.TXT` gets the
aperture-fix line and `Hardware fix: XGA retrace latch, 8-byte display start
units, page flips, palette raster bars, blitter busy waits, sprite HUD
upload, live XVECTOR Boing Ball (R toggles cache)`. Without `HW_FIX`, the sources still
produce the V2 and aperture-fix binaries byte for byte.

**Status.** The default and aperture-fix builds still match `bin/v2/` and
`bin/v2-aperture-fix/` byte for byte. Unicorn CPU-emulator tests of the
retrace code, the sprite upload, the `DREAMS.DAT` loader, and the XDEMO2
page flip passed, and the
disk passed FAT12
read-back. The XDEMO2 test ran the real frame loop with a simulated XGA. It
checked that each flip shows a new page, that no frame is drawn into a shown
or pending page, that `V` returns to the copy, and that every 4 KB page is
rewritten in time for 86Box. The user ran the hardware-fix disk in 86Box, and it works.
Because 86Box does not reproduce the three faults, that run shows the fixes
break nothing but cannot show that they cure the slowdown. Dr. Zeissler ran
the 2026-12-04 cleanup disk on the Model 56; see
[Second Model 56 Report](#second-model-56-report) for what he saw and what
the 2026-12-05 disk changes, and [Third Model 56 Report](#third-model-56-report)
for its hardware results. A headless DOSBox 0.74-3 boot of a test copy
showed that MS-DOS 6.22 still loads the hidden boot files and runs the hidden
`CONFIG.SYS` and `AUTOEXEC.BAT`, and that DES still reads the hidden
`DESCRIPT.ION`. A useful report gives the two exit lines, FPS with vertical
sync on and off, any effects that still look wrong, and the machine, XGA
model, and installed RAM.

### Second Model 56 Report

Dr. Zeissler ran the 2026-12-04 disk on his Model 56 (486SLC2, XGA-2,
16 MB), first without and then with IBM's XGA DOS driver 2.11. The demos
behaved the same either way. DBLIT ran at 30 FPS with vertical sync and about
46 FPS without, without stutter.

| Demo | What he saw | Code diagnosis | Change to test in the 2026-12-05 disk |
| --- | --- | --- | --- |
| XBALLS modes 1–2 | 60 FPS, but a black line sometimes cut the top balls | The bounded erase and redraw ran on the visible page | Page flip with sync on |
| XBALLS modes 3–4 | Heavy flicker | Full clear (3) and band erase (4) on the visible page | Page flip with sync on |
| XBALLS mode 5 | Not reported | — | Page flip with sync on |
| XBALLS modes 6–7 | Slow but correct | — | Page flip with sync on |
| XDEMO2 | With sync on, the background showed leftovers from the previous demo; with `V` (sync off) it was fine | Display start written in 4-byte units | Start written in 8-byte units |
| XGADEMO | Correct but very slow | Two full-screen BitBLTs per frame | Picture composed once; two strip copies per frame |
| XGAPAN | 60 FPS, but the image was broken | Display start written in 4-byte units | 8-byte units and 8-pixel pan steps |

**Display start units.** IBM documents the Display Pixel Map Offset
(registers 40h–42h) in 8-byte units, and XFree86's XGA server writes it that
way. 86Box counts it in 4-byte units, and the demos were written for 86Box.
On a real XGA, every start address pointed to twice the intended VRAM
offset. Start 0 is the same in both units, which is why DBLIT and the
sync-off copy paths looked right. XDEMO2's hidden page at 307,200 was shown
from 614,400, where the previous demo's data was still in VRAM. The fixed
programs write the start through one routine, `write_display_start` in
`xga_vsync.inc`, which divides the byte offset by 8 or 4. The unit follows
the retrace source: 4-byte units only when the program falls back to 3DAh,
as in 86Box; otherwise 8-byte units. A future 86Box that fixed one of these
quirks but not the other would break the panning; the exit line shows which
unit was used. Because the start moves in steps of 8 bytes on a real XGA,
XGAPAN now pans 8 pixels per step there and 4 in 86Box.

**XBALLS page flip.** With sync on, every effect now draws into the page
that is not shown, at VRAM offset 0 or 307,200, and then shows it by
changing the display start. As in XDEMO2, the start is written before the
retrace wait, and each 4 KB VRAM page of the new page is rewritten once so
86Box redraws it. The beam never sees an erased or half-drawn frame. Each
page keeps its own erase state, so the bounded erase removes what was drawn
in that page two frames earlier. The timing sprite does not depend on the
display start. With sync off, XBALLS works as before: modes 1–4 draw on the
visible page and modes 5–7 copy a hidden page to it, so flicker with sync
off is expected.

**XGADEMO strip update.** Each frame used to copy the logo page onto the
hidden page through the mask (640 × 480) and then copy the hidden page to
the display (640 × 480). DBLIT's 46 FPS suggests that one full-screen copy
takes about 22 ms on the Model 56, so two copies alone limit XGADEMO to
about 23 FPS. Now the picture is composed and shown once at start. After
that, only the two scroller strips change, and the mask is fully opaque
there, so each frame copies two 640 × 28 strips (about 12% of one full copy) from
the logo page to the display. The copies run right after the retrace wait
and the palette update, aiming to finish before the beam reaches the first
strip at line 334. This timing passed the simulated-XGA test below, but has
not been measured on the Model 56.

The missing stars in the video are intentional, not a new rendering fault.
After this report, Retro Erik confirmed that XGADEMO should remain starless
and that the rendering speed improvements take priority.

**Verification.** A Unicorn CPU-emulator harness ran the real frame loops of
XBALLS, XGADEMO, XGAPAN, and XDEMO2 against a simulated XGA in two models:
an IBM XGA with 8-byte start units, the 21x5 retrace latch, and BitBLTs
that take time; and 86Box, with 4-byte units, the 3DAh fallback, and its
4 KB-page redraw rule. Both models passed:

| Program | Checks |
| --- | --- |
| XBALLS | 139 frames through all seven modes, ball-count keys, and `V`. With sync on, no drawing into a shown or pending page and no stale pixels; only pages 0 and 307,200 were shown; every 4 KB page was rewritten before a flip (86Box); no register write while the coprocessor was busy. Planted bugs (drawing into the shown page, a too-narrow erase, no page rewrite, start written after the wait) were each caught. |
| XGADEMO | One full composition at start, then exactly two strip copies per frame from the logo page; each finished before the beam reached its strip; the mask is fully opaque in both strips. |
| XGAPAN | Every start write equals 307,200 + 960 × y + x in the right unit; steps of 8 pixels (IBM) and 4 (86Box). |
| XDEMO2 | Only pages 0 and 307,200 shown, in the right unit; no frame drawn into a shown page. |

The harness checks the program logic, not the speed of a real Model 56.
Dr. Zeissler later confirmed the fixes on his Model 56; see the
[third report](#third-model-56-report).

### Third Model 56 Report

Dr. Zeissler tested the 2026-12-05 hardware-fix disk on the same Model 56.
[Watch his video of the new XGA demo build](https://www.youtube.com/watch?v=JVOQV7o_HH4).

| Demo | Model 56 result |
| --- | --- |
| XBALLS | Works perfectly; the page flip fixed the clipping and flicker |
| XDEMO2 | Works fine and runs about as fast as in 86Box |
| XGADEMO | Now runs at full speed |
| XGAPAN | Displays correctly at 60 FPS with vertical sync on |
| DBLIT | 30 FPS without stutter with vertical sync on; 37 FPS with sync off. 86Box shows 60 FPS with sync on. |
| XVECTOR | Works fine; 15 FPS with vertical sync on, and it runs better than in 86Box |

The slower demos are limited by their CPU and drawing work. They are as fast as
the current versions can be made without changing their effects.

### Model 55 SX/XGA-1 Report

Retro Erik tested `XGA-Demos-HwFix_2026-12-05c.img` on his own IBM PS/2
Model 55 SX with an original IBM XGA Display Adapter/A (XGA-1).

![IBM XGA-1 card in slot 2 of the Model 55 SX](Images/Photo%20of%20XGA%20card%20in%2055SX.jpg)

**Installation.** The card sits in slot 2. A battery clock modification made
the Dallas chip taller, so the card did not fit in the bottom MCA slot. No XGA
drivers or other XGA software were installed or running; the demos programmed
the card directly.

| Finding | Result |
| --- | --- |
| Bus width | XGA-1 is a 32-bit MCA card, but it worked in the 55 SX's 16-bit slot |
| Video extension (AVE) | Slot 2 has no auxiliary video extension connector; the card worked without it |
| Monitors | Two monitors were used: planar VGA for DOS and the XGA port for XGA graphics. With only the XGA monitor connected, the XGA is the VGA from power-on; see the [XGA card guide](../xga-card/README.md) |
| After the first demo exits | DOS text and games appear on the XGA port until reboot or power-off, or until `XGAPRIM V` switches back (confirmed on the 55 SX). Whether the onboard VGA still decodes in parallel is not settled; see the [XGA card guide](../xga-card/README.md). |
| Capture | One direct path, and one path through a GBS-C Pro scaler and an Elgato capture card |

**Why XGA takes over.** On exit, the demos put the XGA into its VGA mode
(operating mode 1, port `3C3h` = 1) and then set the old BIOS video mode. This
is correct when the XGA is the system's only VGA, as with the video extension.
Without the extension, the XGA's own VGA keeps answering the VGA ports, so all
later output appears on the XGA monitor. This explanation has not been tested
on hardware.

| Demo | VSync on | VSync off |
| --- | --- | --- |
| DBLIT (XGA BitBLT) | 29.8 FPS | — |
| DCPU (CPU copy) | 0.5 FPS | — |
| XGAPAN | 60 FPS | 108 FPS |
| XGADEMO | about 20 FPS | — |
| XBALLS mode 1, orbit | 60 FPS | 114.7 FPS |
| XBALLS mode 2, sine snake | 60 FPS | 82 FPS |
| XBALLS mode 3, copy stress | 12 FPS | — |
| XBALLS mode 4, dense sine bands | 30 FPS | 32 FPS; the balls flickered |
| XBALLS mode 5, shaded 3D orbit | 20 FPS | 13 FPS |
| XBALLS mode 6, Norwegian flag | 12 FPS | 8 FPS |
| XBALLS mode 7, fish | 8 FPS | 6–7 FPS |
| XDEMO2 | 14 FPS | 10 FPS |
| XVECTOR mode 1, wireframe cube | 15 FPS | — |
| XVECTOR mode 2, solid octahedron | 12 FPS | — |
| XVECTOR mode 3, polygon stress | 2 FPS | — |
| XVECTOR mode 4, torus | 6 FPS | — |
| XVECTOR mode 5, Boing Ball | 6.5–7 FPS | — |

With VSync on, fast demos lock to 60 or 30 FPS. With VSync off, XBALLS modes
1–2 and XGAPAN run faster, but XBALLS modes 5–7 and XDEMO2 run slower, and
XBALLS mode 4 flickers. DBLIT's coprocessor copy is about 60 times faster than
DCPU's CPU copy. XVECTOR falls from 15 FPS for the simple cube to 2–7 FPS
for the filled meshes and polygon stress, which shows the limit of the
386SX-16 for CPU geometry.

## How the XGADEMO Raster Bars Work

**The CGA original.** CGADEMO5 makes its bars with timing, not with pixels.
Each frame it runs 121 loops. Every loop waits for the start of horizontal
blanking on Input Status 1 (3DAh, bit 0), then writes the next byte of a
121-byte table to the CGA colour-select register (3D9h), which sets the
background colour. Each scanline is therefore drawn with its own background
colour, and the logo and text stand in front of it. The table holds 252
frames; the program steps 121 bytes per frame and wraps after frame 251, so
the pattern moves. The CPU races the beam and does nothing else while the
bars are drawn.

**Why XGADEMO cannot do that.**

- XGADEMO runs in the XGA 640 × 480, 256-color mode. Every pixel is a VRAM
  byte looked up in the palette. There is no CGA colour-select register in
  this mode, so a write to 3D9h does not change the picture.
- IBM's manual lists only the XGA's VGA and 132-column text modes as
  answering VGA I/O addresses, so a real XGA is not expected to drive 3DAh in
  this mode. 86Box does drive bit 3 from its XGA scanout, so it cannot show
  this.
- The only retrace flag the demo could use is XGA Interrupt Status (21x5)
  bit 0, start of vertical blanking, which IBM's `XGAKIT.ASM` uses for its
  palette load. No usable horizontal-retrace flag, line counter, or line
  interrupt was found, so the CPU has nothing to lock 121 per-scanline
  writes to.

**The older XGADEMO builds.** Every frame they cleared the hidden page and
drew each band with its own XGA fill, skipping bands whose table value is
`10h` (black). Each fill was followed by a busy wait, up to 121 times per
frame. 86Box finishes a command inside the register write, so it hides this
cost. How much of the Model 56's slowness the fills caused has not been
measured.

**The hardware-fix build.** The bands are drawn once, and only their palette
entries change.

At start, once:

1. `render_logo` and `render_footer` draw the logo and the two static footer
   lines into an off-screen logo buffer.
2. `init_raster` clears the hidden page, then fills 121 bands on it, each
   640 × 2 pixels at y = 40 + 2 × i. Band i uses palette index 32 + i
   (indices 32–152), so every band has its own palette entry. No later
   command redraws a band.
3. `overlay_logo` copies the logo buffer onto the hidden page through
   `XGAMASK.DAT`. The mask covers the logo pixels and four full-width text
   strips (two scrollers, two footer lines), so the bands behind them are
   left untouched. `present_frame` then copies the finished picture to the
   display.

Every frame, in this order:

1. `scroll_column` runs for each scroller. It shifts the scroller strip left
   by 8 pixels inside the logo buffer and draws the next font columns at the
   right edge.
2. `wait_vsync` waits for vertical retrace. It is skipped when `V` has turned
   sync off.
3. `update_raster_palette` takes the next 121-byte slice of the same table as
   CGADEMO5. It sets the palette start index to 32 through registers 60h and
   61h, selects the palette data register (65h), streams 121 RGB triplets
   (363 bytes) through I/O base + 0Bh, and writes the palette mask (register
   64h) back as FFh. Table value `10h` maps to black.
4. `present_scrollers` copies the two 640 × 28 scroller strips (lines 334 and
   380) from the logo buffer to the display. The mask is fully opaque there,
   so this gives the same picture as the full masked overlay and copy that
   the first palette build ran every frame. The music then advances and the
   keyboard is checked.

**The table.** `assets/xgademo_raster.bin` holds 252 frames of 121 bytes
(30,492 bytes). `tools/make_cgademo_assets.py` builds it from the sine
position tables in `CGADEMO5-NASM.asm`, so the bars move as in CGADEMO5. Rows
0–9 and 110–119 hold the same red bar in every frame, so the red bars at the
top and bottom never move. Five 10-row bars, each shaded from a dark edge to a
bright centre, slide between them in the order red, yellow, green, cyan,
blue. They read the same sine table from different starting points, and a
later bar overwrites an earlier one where they cross. `10h` is black: no bar
on that row.

**How it differs from CGADEMO5.**

- **Timing.** CGADEMO5 changes the colour as the beam reaches each scanline.
  XGADEMO rewrites all 121 palette entries at once, once per frame, at the
  start of vertical blanking on a real XGA. With sync off, the rewrite can
  land mid-frame, so part of a frame may show the previous colours.
- **Band height.** The artwork is doubled and starts 40 rows down, so each of
  the 121 bands is two pixel rows tall.
- **Palette use.** Entries 32–152 belong to the bars; entries 0–31 keep the
  demo and CGA colours.
- **No blanking.** IBM's `XGAKIT.ASM` also loads its palette at the start of
  vertical blanking, but first sets the palette mask to 0, which blanks the
  screen. XGADEMO leaves that step out so the picture stays visible.
- **No starfield.** It was removed because erasing stars against the animated
  background left dotted trails. Keeping it out was confirmed after the
  second hardware report; the missing stars in that video are expected.
- **Status.** The palette bars were confirmed in 86Box on an earlier build
  with the stars. On the Model 56, the starless build was very slow until the
  strip-only update, which Dr. Zeissler reported runs at full speed.

## How XVECTOR Works

XVECTOR scales its 0-63 palette channels to the XGA's 8-bit range for brighter
vector and solid colors. Retro Erik confirmed the corrected brightness.

In mode 1, the 386SX rotates eight cube vertices around the X and Y axes
using a 256-step integer sine table, projects them, and selects the twelve
edge endpoints. The XGA coprocessor receives each endpoint pair and draws
the 2D line. Both axes complete a full turn without the position reset of
the earlier offset-square version. XGA also clears the hidden 640 × 480 page
and presents it with a VRAM-to-VRAM BitBLT. The CPU does not rasterize edges.

Mode 2 draws eight triangular faces of an octahedron.
Each frame the CPU rotates six vertices around one axis with the integer
sine table, projects them orthographically (no perspective divide yet), sums
the three rotated Z values per face, and bubble-sorts the eight faces
farthest-first. The XGA then draws each face's three edges into the 1-bit
boundary map and fills it with its own palette color, one Area Fill per
face. The XGA has no z-buffer, so this CPU-side painter's-algorithm sort is
what keeps nearer faces drawn over farther ones. Earlier builds showed
horizontal stripes. Boundary drawing now uses XOR with mask-map scissoring
disabled, as required by the
[XGA Software Programmer's Guide](https://www.transputer.net/ibooks/72-oek-258-00/xgaprog.pdf).
The equatorial vertices share a scan line, and edge-on faces narrower than
two pixels are skipped. The author confirmed that the resulting solid has
no remaining stripes.

Mode 3 starts with 64 filled triangles and can be adjusted from 8 to 512.
Two triangles form each colored diamond. The diamonds move independently
using offset phases from the integer sine table. For every triangle, the XGA
coprocessor clears only its 30 × 22 area in the 1-bit boundary map, draws
three boundary lines with XOR, then performs an Area Fill PxBlt into the
hidden 8-bit page. Thus `P` counts separate hardware polygon fills per frame,
while FPS includes CPU setup, the final page copy, and optional VSYNC waiting.

Mode 4 is a filled 3D torus. `make_vector_torus.py` generates 128 vertices
and 128 quads. The 386SX rotates the vertices, projects them, sorts quads by
depth, and skips back-facing or twisted quads. The default hybrid renderer
looks up the 512-phase area-boundary table by rotation and quad index. XGA
clears a small area of the 1-bit VRAM map, draws four XOR area-boundary lines,
and fills the bounded rectangle for a clean quad. Quads whose simulated
boundary has an odd scanline or a larger shape mismatch use the established
system-RAM mask and XGA masked BitBlt. `M` selects the RAM mask for all quads.
The Area Fill command uses octant 0, as IBM requires increasing X for this
operation. The four boundary lines may each run in either direction.
`P` shows the quads actually filled in that frame. Integer geometry checks
found 60–67 visible quads across a full rotation. Modes 4–6 render into the
hidden 307,200-byte page and present it with one XGA BitBlt. An attempted
display-start page flip showed only a small fragment of the torus in 86Box
and was removed.

In the author's preceding 86Box capture, mode 5 showed about 34.3 FPS,
29.0 ms CPU, and 0.0 ms WAIT; mode 4 showed about 31.3 FPS, 31.8 ms CPU,
and 0.0 ms WAIT. `WAIT` measures explicit coprocessor and retrace stalls;
it does not isolate all emulated XGA work from the HUD's `CPU` figure. The cached
Boing grid replaces 51 line commands per frame with one XGA BitBlt, and
sphere depth sorting has been removed. CPU-generated quad masks replace
boundary lines and Area Fill with one masked BitBlt per visible quad. The
user confirmed that the VRAM mask removed the stripes but reduced speed
from about 26 to 6.0 FPS. With fixed-point edge stepping, the user's 64-quad
capture still showed 154.4 ms CPU and 9.3 ms WAIT per frame. This indicates
that edge division was not the main cost. The RAM-mask version reached
8.5 FPS, 106.9 ms CPU, and 9.4 ms WAIT for 56 Boing quads, without stripes.
In 86Box, a write to the XGA command register executes the operation in the
same emulator call. An experimental timing HUD showed a much larger mask
cost than fill cost, but its `MASK` value exceeded the entire frame time;
those stage milliseconds were not reliable and have been removed. The
hybrid uses Area Fill for roughly half of the visible torus quads at many
rotation phases. Its table is generated by `make_vector_area_safety.py` from
the mesh and 86Box's area-boundary line rules. The user confirmed that the
full-page present and RAM mask in the preceding build show the complete torus
and ball. In the first hybrid test, the torus measured 12.7 FPS in Area Fill
mode and 9.3 FPS in pure mask mode, but Area Fill produced malformed quads.
The fourth Area Fill edge had used a stale endpoint from an earlier mask quad;
the current build explicitly closes every quad before drawing its boundary.
The author confirmed the corrected torus is visually complete at about
14.1 FPS, 67.6 ms CPU, and 0.0 ms WAIT in 86Box.

Mode 6 is a convex faceted crystal. `make_vector_crystal.py` generates 120
vertices over six profile rings and 100 colored facets. The pointed end
facets use a repeated vertex; their zero-length edge is skipped. Backface
culling removes hidden facets, so this mesh needs no depth sort. A third
512-phase safety table selects direct XGA Area Fill for clean outlines and
the RAM-mask/XGA BitBlt path for the rest. Static geometry checks found
40–50 visible facets at representative rotation phases, with 25–50 using
Area Fill. `M` can force every facet through the mask for comparison.

### Moving Polygon Stress Results

The author measured these values with the XGA setup shown in the screenshots.
`P` counts filled triangles per frame; FPS measures the entire frame.

| Filled triangles | FPS | CPU (ms) | WAIT (ms) |
| ---: | ---: | ---: | ---: |
| 64 | 74.3 | 13.4 | 0.0 |
| 128 | 37.4 | 26.7 | 0.0 |
| 256 | 18.7 | 53.4 | 0.0 |
| 512 | 9.3 | 106.9 | 0.0 |

The rate is approximately 4,800 filled triangles per second across these
settings. Doubling `P` almost doubles frame time. The reported `WAIT` stayed
at 0.0 ms, so the measurements show little or no time waiting for XGA to
finish commands; CPU geometry and command setup remain part of the FPS cost.
In 86Box, synchronous command emulation can also contribute to `CPU`.
This is end-to-end demo throughput, not a standalone coprocessor benchmark.

The default `XVECTOR.COM` is 42,897 bytes. Its VRAM layout uses the
visible page at offset 0, hidden page at offset 307,200, 1-bit pattern map
at offset 614,400, and cached Boing room at offset 652,800. In the hardware-fix
build, offsets 960,000–988,799 hold the temporary Boing sprite and mask.
The torus, Boing, and crystal modes temporarily remap the 1-bit pattern map to
a 2,048-byte buffer inside the COM program's conventional RAM when a mask
fallback is used.
Three 8,192-byte phase tables select the fill method. No vector artwork is
loaded. The shared
runtime waits for the coprocessor before map or command changes, and `Esc`
restores the previous DOS video mode.

## XVECTOR Test Status

| Check | Status |
| --- | --- |
| NASM assembly and COM-size check | Passed; 42,897-byte `XVECTOR.COM` |
| Hardware-fix cached Boing build | In 86Box (Model 55 SX, 4 MB), all 32 corrected poses matched the live renderer pixel for pixel over the room grid. The optional cache was slower there; physical XGA performance is untested. |
| Revision c renderer selection | A CPU-emulator test of the floppy executable confirmed that `5` starts live without allocating the cache, `R` selects cached playback, and `R` returns to live. With a failed DOS allocation, the ball stayed live. |
| Disk FAT read-back | The revision c image contains the live-default `XVECTOR.COM`, byte-identical to the standalone build. |
| Palette brightness | Retro Erik confirmed the corrected colors |
| Area safety table generation | Passed for 512 rotation phases and all three meshes |
| Static mode/register review | Passed for hidden-page setup, present BitBLT, bounded waits, and boundary XOR/mask settings |
| Rotating cube | Full-cycle geometry checked; visual test pending |
| Solid octahedron | User confirmed the corrected build has no remaining stripes |
| Moving polygon stress, mode 3 | User measured 64-512 filled triangles; see table above |
| Filled torus, mode 4 | User confirmed the corrected hybrid renders the whole torus at about 14.1 FPS |
| Boing Ball, mode 5 | Retro Erik confirmed `R` restored the live ball in 86Box on the earlier disk. Its cached renderer read colors from the wrong segment and reversed the mask bits within each byte; revision b fixes both. |
| Faceted crystal, mode 6 | Build and static rotation checks passed; 86Box visual and FPS test pending |
| Physical IBM PS/2 Model 56/XGA-2, 2026-12-05 hardware-fix disk | Dr. Zeissler reported that XVECTOR works fine at 15 FPS with vertical sync on, better than in 86Box |
| Physical IBM PS/2 Model 55 SX/XGA-1, 2026-12-05c disk | Retro Erik measured 15 FPS in mode 1, 12 FPS in mode 2, 2 FPS in mode 3, 6 FPS in mode 4, and 6.5–7 FPS in mode 5, all with vertical sync on; see the [Model 55 SX report](#model-55-sxxga-1-report) |

## How the Panorama Programs Work

`DREAMS.DAT` contains a 768-byte RGB palette followed by 614,400 indexed
pixels for a 960 × 640 image. The visible 640 × 480 area uses 307,200 bytes
in XGA map A; the source image uses 614,400 bytes in map B. Together they
use 921,600 of the card's 1,048,576 VRAM bytes. The image loads from floppy
to VRAM once, and animation then reads VRAM. The machine's 4 MiB RAM does
not hold the whole image.

All three programs show `FPS:000.0` using an XGA 64 × 64 hardware sprite.
FPS counts completed program loops against BIOS ticks over about two
seconds. The display caps at **999.9**. It does not count distinct images
actually scanned out. An 86Box reading does not establish physical XGA-1
speed. With `S` (or `V` in the hardware-fix build) enabled, `XGAPAN` waits
before changing the display start
address and `DBLIT` waits before each copy; one visible buffer can still tear.

`XGAPAN` changes the XGA display start address instead of copying 307,200
pixels each loop. To make 86Box redraw after the change, it rewrites one
unchanged byte per 4 KiB page of the source image. In the hardware-fix build
it pans 8 pixels per step on a real XGA, which counts the start in 8-byte
units, and 4 pixels in 86Box. `DBLIT` uses the XGA
coprocessor for VRAM-to-VRAM copies. `DCPU` moves the same viewport through
the CPU and a 640-byte RAM row buffer.

A future rotating zoom of a large bitmap needs another method. XGA BitBLT
copies rectangles without arbitrary rotation or scaling. Narrow strips,
precomputed images, or CPU calculations could approximate the effect, but
performance on a 386SX-16 must be measured before choosing an approach.

## Project Layout

| Path | Contents |
| --- | --- |
| `src/` | NASM sources and include files, including generated tables and meshes |
| `assets/` | Source art, generated data, preview images, and `DESCRIPT.ION` for the optional DES.COM listing |
| `tools/` | `build.py`, the boot disk builder, and the asset generators |
| `bin/v2/` | V2 programs, run-time data, and the combined boot disk |
| `bin/v2-aperture-fix/` | Aperture-fix programs, run-time data, and boot disk |
| `bin/v2-hw-fix/` | Hardware-fix programs, run-time data, and boot disk |
| `bin/v2-hw-fix-cleanup/` | Updated hardware-fix programs, run-time data, and boot disk |
| `test/86box/` | 86Box configuration for a PS/2 Model 55 SX with XGA, its NVRAM files, and the IBM Reference Disk image |
| `Screenshots/` | 86Box captures and videos |
| `Images/` | Hardware photos and other images |
| `versions/v1/` | Preserved V1 source, data, disks, and `SHA256SUMS.txt` |

| Source in `src/` | Contents |
| --- | --- |
| `xga_dreams.asm`, `dreams_asset.inc` | Shared V2 source for the three panorama programs and the image check values |
| `xga_balls.asm`, `xga_balls_runtime.inc`, `xga_balls_hud.inc` | Ball animation, XGA setup, and timing sprite |
| `xga_balls_sine.inc`, `xga_dense_palette.inc`, `xga_orbit_palette.inc`, `xga_orbit3d_frames.inc`, `xga_flag_palette.inc`, `xga_flag_colors.inc`, `xga_morph_shapes.inc`, `xga_morph_palette.inc` | Generated ball tables |
| `xga_vector.asm`, `xga_torus_mesh.inc`, `xga_boing_mesh.inc`, `xga_crystal_mesh.inc`, `xga_area_safety.inc` | XVECTOR rotating solids, polygon stress, generated meshes, and the 512-phase Area Fill fallback table |
| `xdemo.asm`, `xdemo2.asm`, `xdemo_scene.inc`, `xdemo_art.inc` | XDEMO2 and the obsolete, source-only XDEMO, built on `xga_vector.asm` |
| `xgademo.asm` | XGADEMO, the CGADEMO5 port |
| `xga_primary.asm` | `XGAPRIM`, the XGA status report and XGA/onboard VGA display selector |
| `xga_mode_640.inc` | XGA 640 × 480 register table generated from `XGAKIT.ASM` |
| `xga_vsync.inc` | Hardware-fix retrace detection, bounded retrace wait, display start units, and exit report |

`versions/v1/` can be rebuilt, but new experiments belong in V2 files.

## Screenshots

XBALLS modes 1-6 running in 86Box. The mode-7 fish has a Python reference
preview above, but no 86Box screenshot here yet.

| Orbit (1) | Sine snake (2) |
| --- | --- |
| ![XBALLS orbit in 86Box](Screenshots/Xballs%20Demo%201.png) | ![XBALLS sine snake in 86Box](Screenshots/Xballs%20Demo%202%20-%20Sine%20snake.png) |
| Copy stress (3) | Dense sine bands (4) |
| ![XBALLS copy stress in 86Box](Screenshots/Xballs%20Demo%203%20-16x16.png) | ![XBALLS dense sine bands in 86Box](Screenshots/Xballs%20Demo%204.png) |
| Shaded 3D orbit (5) | Norwegian flag (6) |
| ![XBALLS shaded 3D orbit in 86Box](Screenshots/Xballs%20Demo%205.png) | ![XBALLS Norwegian flag in 86Box](Screenshots/Xballs%20Demo%206%20-%20Norwegian%20Flag.png) |

[Watch XBALLS mode 6 in 86Box](Screenshots/Xballs%20Demo%206.mp4).

XDEMO2 running in 86Box with the XGA title, octahedron, starfield, and
bottom scroller:

![XDEMO2 running in 86Box](Screenshots/xdemo2.png)

[Watch XDEMO2 running in 86Box](Screenshots/Xdemo2.mp4).

An earlier XGADEMO build running in 86Box with the TCB logo, raster bars, starfield, and two
independent scrollers:

![XGADEMO running in 86Box](Screenshots/XGADEMO.png)

[Watch XGADEMO running in 86Box](Screenshots/XGADEMO.mp4).

[Watch Dr. Zeissler's Model 56 test of the new XGA demo build](https://www.youtube.com/watch?v=JVOQV7o_HH4).

![Preview of the Dreams artwork](assets/Dreams-XGA-preview.png)

The following software preview shows four torus orientations. It is a
geometry check, not an XGA capture.

![Software preview of four filled torus orientations](assets/xga_torus_preview.png)

The crystal preview shows four projected orientations. It checks mesh shape
and backface culling; it is not an XGA capture.

![Software preview of four faceted crystal orientations](assets/xga_crystal_preview.png)

## Testing, Credits, and License

At the start of V2 development, the three panorama COM files and
`DREAMS.DAT` matched V1 byte for byte. The disk builder verifies new FAT
contents by reading them back. The user confirmed that the V2 panorama disk
boots `DBLIT` in 86Box. The panning program and `DCPU` have not been retested from that
V2 disk. An earlier `XBALLS` image passed build and disk read-back checks,
and the user reports that it now works in 86Box. The exact regression key
sequence was not separately recorded.

Original XGA Demos source code, documentation, and artwork by Dag Erik
Hagesæter / Retro Erik are licensed under the [Creative Commons
Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/legalcode).
You may share and adapt this original material for non-commercial purposes
with appropriate credit, a link to the license, and an indication of changes.
Bundled DOS 6.22 files and third-party demo material are not covered by this
license grant and retain their own terms. Contributions and test reports
should state the machine, installed RAM, XGA model, emulator version if used, disk image,
VSYNC setting, ball count, observed FPS, and, for the hardware-fix disk, the
`Vsync source` line printed at exit.

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code** ·
[Retro Erik on YouTube](https://www.youtube.com/@RetroErik)
