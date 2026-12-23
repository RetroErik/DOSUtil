# IBM XGA-1 on the PS/2 Model 55 SX

A practical guide to installing and using an IBM XGA Display Adapter/A
(XGA-1) in an IBM PS/2 Model 55 SX: which slot to use, how to make DOS use
the XGA output, which VESA driver to load, how to run IBM's own XGA demos,
and how fast the XGA is compared with the onboard VGA. Everything here was
tested on real hardware unless marked otherwise.

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code** ·
[Retro Erik on YouTube](https://www.youtube.com/@RetroErik)

![Platform](https://img.shields.io/badge/Platform-MS--DOS-blue)
![Machine](https://img.shields.io/badge/Machine-IBM%20PS%2F2%2055%20SX-lightgrey)
![Bus](https://img.shields.io/badge/Bus-Micro%20Channel-orange)
![CPU](https://img.shields.io/badge/CPU-80386SX-green)
[![License: CC BY-NC 4.0](https://img.shields.io/badge/License-CC%20BY--NC%204.0-green)](https://creativecommons.org/licenses/by-nc/4.0/)

## Overview

The Model 55 SX has VGA on the system board. An XGA-1 adds a second display
output with its own VGA-compatible mode and a fast extended graphics mode.
With a monitor on the onboard VGA port, DOS stays on the onboard VGA. This
guide shows how to move DOS to the XGA, and what that gains.

| Item | Result on the 55 SX |
| --- | --- |
| Card | IBM XGA Display Adapter/A (XGA-1), 1 MB VRAM, MCA ID `8FDBh` |
| Slot | Slot 2; a 32-bit card in a 16-bit slot, no video extension connector |
| DOS on the XGA output | Unplug the onboard VGA monitor, or use `XGAPRIM` |
| Speed | VGA video writes about 5–7 times faster than the onboard VGA |
| VESA modes | `SVGAVESA` for normal VESA programs |
| IBM XGA software | Needs the XGA as the active display at boot |

## Quick Start

1. Install the XGA-1 in a free MCA slot and run the Reference Disk.
2. Connect the monitor to the **XGA port only** and boot. DOS appears on the
   XGA output by itself.
3. For VESA programs, run `SVGAVESA` before starting them.
4. For IBM's XGA demos, add `XGAAIDOS.SYS` to `CONFIG.SYS` (see
   [IBM XGA Software](#ibm-xga-software)).

With two monitors connected, use `XGAPRIM.SYS X /Q` in `CONFIG.SYS` instead
of unplugging the onboard monitor.

## Installation

![IBM XGA-1 card in slot 2 of the Model 55 SX](../xga-demo/Images/Photo%20of%20XGA%20card%20in%2055SX.jpg)

| Finding | Result |
| --- | --- |
| Slot | The card sits in slot 2. A battery clock modification made the Dallas chip taller, so it did not fit in the bottom slot |
| Bus width | The XGA-1 is a 32-bit MCA card, but it works in the 55 SX's 16-bit slot |
| Video extension (AVE) | Slot 2 has no auxiliary video extension connector; the card works without it, but POST reports error `15201` |
| Configuration | Run the Reference Disk after installing the card, as for any MCA adapter |
| I/O base | `2160h` on this card (POS `102h`-`105h` = `0Dh 6Eh 02h CEh`) |

Without the video extension connector, the XGA cannot pass its VGA picture
through the onboard VGA. It drives its own monitor port instead, which is
why the choice of active display below matters.

**POST error `15201`.** At boot the 55 SX reports error `15201`: the card
found problems when running its VGA tests against itself. A likely cause is the missing video extension
connector: in a slot with the connector, the XGA works together with the
onboard VGA, and the test may expect that. This has not been confirmed. The
card works normally after the error, both as VGA and in extended graphics
modes.

## Choosing the Active Display

The PS/2 has two VGAs: the onboard one and the XGA's VGA-compatible mode.
Only one of them shows DOS.

| Setup | Which output shows DOS | Notes |
| --- | --- | --- |
| Monitor on the onboard VGA port (with or without an XGA monitor) | Onboard VGA | The XGA starts in extended graphics mode (`04h`) |
| Monitor on the XGA port only | XGA | The XGA takes over at power-on by itself |
| Both monitors and `XGAPRIM X` or `XGAPRIM.SYS X` | XGA | Switch back with `XGAPRIM V` |

**Simplest: unplug the onboard VGA monitor.** With no cable on the onboard
VGA port, the PS/2 starts with the XGA as its VGA, and no utility is needed.
IBM's `SVGAVESA` documentation says the same: a system-board VGA must not have
a monitor attached if the XGA is to be the VGA.

**Two monitors: use `XGAPRIM`.** It moves DOS to the XGA output without a
reboot, and back again with `V`. In `CONFIG.SYS` it does the same at every
boot:

```text
DEVICE=C:\XGAPRIM.SYS X /Q
```

After `XGAPRIM X`, the onboard VGA monitor keeps its signal but shows only a
plain white screen ([photo](../xga-demo/Screenshots/onboard-vga-55sx-after-xgaprim-x.jpg)).
The two VGAs do not show DOS at the same time.

**The XGA-only setup worked best in testing.** VIDSPEED ran every standard
mode cleanly with only the XGA monitor connected. After `XGAPRIM X` with both
monitors connected, VIDSPEED blanked part of the screen in some modes and
measured text mode much slower (see [Benchmarks](#benchmarks)).

## XGAPRIM Utility

`XGAPRIM` selects which VGA output DOS uses on a PS/2 with onboard VGA and an
IBM XGA-1 or XGA-2. It needs no XGA driver and no reboot, and it does not
change the POS configuration. It is part of the
[XGA demo project](../xga-demo/README.md); the files are
[`XGAPRIM.COM`](../xga-demo/bin/v2/XGAPRIM.COM) and
[`XGAPRIM.SYS`](../xga-demo/bin/v2/XGAPRIM.SYS), built from
[`src/xga_primary.asm`](../xga-demo/src/xga_primary.asm).

### Commands

```text
A:\>XGAPRIM
A:\>XGAPRIM X
A:\>XGAPRIM V
A:\>XGAPRIM T
A:\>XGAPRIM X /Q
A:\>XGAPRIM /?
```

| Command | What it does | 55 SX result |
| --- | --- | --- |
| `XGAPRIM` | Prints a read-only status report | Confirmed |
| `XGAPRIM X` | Moves DOS output to the XGA card's VGA output | Confirmed |
| `XGAPRIM V` | Moves DOS output back to the onboard VGA | Confirmed |
| `XGAPRIM T` | Probes whether the onboard VGA still decodes VGA addresses | Runs; result inconclusive |
| `/Q` | Hides the success message; errors are still shown | Confirmed |
| `/?` | Shows help | Confirmed |

Options may be written with or without `/` or `-`, in any case and order.

| Errorlevel | Meaning |
|---:|---|
| 0 | OK |
| 1 | No XGA adapter found |
| 2 | Unknown option; help is shown |

### Status Report

This is the report after a cold boot with a monitor on the onboard VGA port
(the current build also prints an `Active display` line):

```text
XGAPRIM status (read only)
BIOS video mode  : 03h
Port 94h         : FFh
Port 3C3h        : 01h
Onboard VGA      : ID FFFFh, POS 102h 01h (enabled)
XGA adapter      : slot 2, XGA-1 (ID 8FDBh)
XGA POS 102-105h : 0Dh 6Eh 02h CEh
XGA I/O base     : 2160h
XGA op mode      : 04h  Extended graphics
XGA aperture ctl : 00h
```

The report changes no settings. It briefly enters POS setup mode to read the
adapter IDs, as the Reference Disk does. `Active display` reads
`XGA card (VGA path)` when the XGA operating mode is `01h` or `03h`, and
`Onboard VGA` otherwise
([capture](../xga-demo/Screenshots/xgaprim-55sx-active-display.png)).

### How X and V Work

`XGAPRIM X` finds an IBM XGA-1 or XGA-2 in the MCA POS slots, enables its
VGA-compatible display path (operating mode `01h`), and restores the current
BIOS video mode. DOS text and later VGA programs then appear on the XGA
output until reboot or `XGAPRIM V`.

`XGAPRIM V` resets the XGA registers, sets the XGA palette mask to zero to
blank the XGA output, puts the XGA back in operating mode `04h` as found after
a cold boot, writes `01h` to port `3C3h`, and restores the BIOS video mode on
the onboard VGA. A later `XGAPRIM X` restores the palette mask.

### Boot Driver: XGAPRIM.SYS

`XGAPRIM.SYS` (3350 bytes) is the same program built as a DOS device driver.
It takes the same options, runs once during `CONFIG.SYS` processing, and
keeps only its 96-byte header resident. Without `X` or `V` it prints the
status report. Errors are printed but do not stop the boot.

### Decode Test: XGAPRIM T

`XGAPRIM T` tries to find out whether the onboard VGA still decodes the VGA
addresses while the XGA is active. With interrupts off, it writes and reads
back the Graphics Controller Set/Reset register (ports `3CEh`/`3CFh`) and a
word at the end of the text memory window (`B800:7FFEh`, off-screen), in the
current XGA operating mode and in modes `00h` and `04h`:

```text
XGAPRIM VGA decode test
Current mode 01h: ports yes, memory yes
XGA mode 00h:     ports yes, memory yes
XGA mode 04h:     ports yes, memory yes
In modes 00h and 04h the XGA VGA path is off;
"yes" there means the onboard VGA still decodes.
```

On the 55 SX every line read `yes`, both after `XGAPRIM X`
([capture](../xga-demo/Screenshots/xgaprim-55sx-decode-test-xga.png)) and
after `XGAPRIM V`
([capture](../xga-demo/Screenshots/xgaprim-55sx-decode-test-onboard.jpg)).
**The result is inconclusive.** The test assumes that modes `00h` and `04h`
switch off the XGA's VGA path, which has not been verified, so the answers
could come from either card. The last two lines of the output claim more
than the test shows. If the XGA screen looks wrong afterwards, run
`XGAPRIM X` again.

### Build History

| `XGAPRIM.COM` size | Change | 55 SX result |
| ---: | --- | --- |
| 1596 bytes | First build | Detected the card, but printed past the POS bytes |
| 1609 bytes | Status report fixed | Confirmed |
| 1717 bytes | Added `V` | Confirmed |
| 1933 bytes | Added `/Q` and the `Active display` line | Confirmed |
| 2508 bytes | Added `T` (current) | Runs; result inconclusive |

## VESA Drivers: SVGAVESA vs XGAVESA

DOS and standard VGA games (text, 320x200x256, 640x480x16) need no driver
once the XGA is the active display. Programs that ask for VESA modes need one
of IBM's two VESA TSRs for the XGA (version 1.00 release 05, 1992). Load
only one at a time; `XGAVESA /U` or `SVGAVESA /U` unloads.

| Driver | Purpose | Modes on the XGA-1 |
| --- | --- | --- |
| `SVGAVESA.EXE` | Std VESA SVGA modes for most VESA games | `100h` 640x400x256, `101h` 640x480x256, `10Eh` 320x200x64K, `111h` 640x480x64K, `105h` 1024x768x256 |
| `XGAVESA.EXE` | VESA XGA modes for rare XGA-aware apps | `228h` 640x400x256, `208h` 640x480x256, `284h` 1024x768x16, `288h` 1024x768x256 |

`SVGAVESA` follows the normal VESA SuperVGA standard used by most DOS
programs with SVGA support. `XGAVESA` follows the separate VESA XGA
standard, which few programs use; VIDSPEED, for example, finds no usable
modes with it and reports `... mode required`. Programs that drive the XGA
hardware directly need neither driver.

According to the drivers' `READ.ME`
([SVGAVESA modes](../xga-demo/Screenshots/svgavesa-readme-modes.png),
[XGAVESA modes](../xga-demo/Screenshots/xgavesa-readme-modes.png)):

- The 64K-colour modes and 1024x768x256 need 1 MB VRAM.
- 1024x768 needs an IBM 8514, 8515, 8516, or 8517 monitor.
- 800x600 modes exist only on the XGA-2.
- The 132-column and 80x60 text modes (`108h`-`10Ch`) work only if the XGA
  is the VGA at power-on (no monitor on the onboard VGA).
- Programs that write the VGA palette or wait for VGA retrace directly, not
  through the BIOS, may fail or lock up under `SVGAVESA`.
- `SVGAVESA` does not work in a DOS session under Windows 3.x.

With both monitors connected and the onboard VGA active, `SVGAVESA` printed
a note that text and non-XGA modes display on the onboard monitor, and that
it should be detached for the XGA display to be used
([capture](../xga-demo/Screenshots/svgavesa-55sx-onboard-vga-note.jpg)).
VESA programs started there drew on the XGA output and returned DOS to the
onboard VGA afterwards. Started from the XGA output, DOS stayed on the XGA.

## IBM XGA Software

IBM's XGA programs for DOS use the **XGA Adapter Interface** driver,
`XGAAIDOS.SYS` (version 2.02). It loads from `CONFIG.SYS` with the path to the
DMQS monitor information files:

```text
DEVICE=C:\XGAPRIM.SYS X /Q
DEVICE=C:\XGAPCDOS\XGAAIDOS.SYS C:\XGA$DMQS\
```

`XGAAIDOS.SYS` loads only when the XGA is the active display. With a monitor
on the onboard VGA and no `XGAPRIM.SYS`, it reported `VGA` and did not load.
With `XGAPRIM.SYS X` before it, it reported `XGA` and loaded. Whether it also
loads with the onboard VGA monitor unplugged and no `XGAPRIM.SYS` has not
been tested.

| Program | Result | Requirements |
| --- | --- | --- |
| `XGADEMO.EXE` (in `XGAPCDOS`) | Draws one static picture and waits for `Enter` ([capture](../xga-demo/Screenshots/ibm-xgademo-55sx-xga-1.png)) | `XGAAIDOS.SYS` |
| IBM **XGA Demonstration** (1992, Mike O'Hara, Analysts International Corporation) | Runs ([title screen](../xga-demo/Screenshots/ibm-xga-demonstration-55sx.png), [YouTube video](https://youtu.be/bUR0JdwmguY)) | `XGAAIDOS.SYS` and a 3 MB RAM drive as `D:` |

![IBM XGA Demonstration on the Model 55 SX with XGA-1](../xga-demo/Screenshots/ibm-xga-demonstration-55sx-logo.png)

On this PC the RAM drive is `D:`. With one hard-disk partition, for example:

```text
DEVICE=C:\DOS\HIMEM.SYS
DEVICE=C:\DOS\RAMDRIVE.SYS 3072 /E
```

### XGA Butterfly Demo Package

[`XGA Butterfly demo.zip`](XGA%20Butterfly%20demo.zip) contains IBM's XGA
Demonstration (the "IBM XGA-2 Butterfly Demo with New Graphic Images") with
`XGAAIDOS.SYS` included. IBM's original instructions are in `XGADEMO.RME`;
`Readme.txt` has short setup notes.

Watch it running on this Model 55 SX with this XGA-1:
[IBM XGA Butterfly demo on YouTube](https://youtu.be/bUR0JdwmguY).

1. Unzip to any folder, for example `C:\XGADEMO`.
2. Load the driver in `CONFIG.SYS`, after `XGAPRIM.SYS X` if the onboard VGA
   monitor is connected:

   ```text
   DEVICE=C:\XGAPRIM.SYS X /Q
   DEVICE=C:\XGADEMO\XGAAIDOS.SYS
   ```

3. Add a 3 MB RAM drive (see above).
4. Edit `DEMO.BAT` so its drive letter matches the RAM drive. It ships as
   `demo_rd E:\`; use `demo_rd D:\` for a RAM drive on `D:`.
5. Run `DEMO.BAT`. Without a RAM drive, run `DEMONORD.BAT` or `BLITDEMO.BAT`.

`Adapter Interface not installed` means `XGAAIDOS.SYS` is not loaded. To
exit, press `Ctrl+Break`, answer `Y`, then type `MODE CO80`.

## Benchmarks

Retro Erik ran these on the 55 SX (386SX), one run per result. The standard
VGA VIDSPEED rows were measured with a monitor on the XGA port only; the other
XGA results were measured after `XGAPRIM X` with both monitors connected.
Higher is better in every column.

| Benchmark | Mode | Unit | Onboard VGA | XGA-1 | XGA gain |
| --- | --- | --- | ---: | ---: | ---: |
| Superscape 3DBench 1.0 | 320x200x256 | FPS | 3.5 | 4.9 | 1.4x |
| VRAMSPEED | 256-colour, 16-bit writes | kB/s | 650 | 4444 | 6.8x |
| VIDSPEED 3.0 `1` | 80x25 text | bytes/ms | 609 | 3390 | 5.6x |
| VIDSPEED 3.0 `L` | 320x200x256 | bytes/ms | 608 | 3391 | 5.6x |
| VIDSPEED 3.0 `W` | 360x480x256 | bytes/ms | 670 | 3409 | 5.1x |
| VIDSPEED 3.0 `M` | 640x480x16 | bytes/ms | 596 | 3392 | 5.7x |
| VIDSPEED 3.0 `S` | 640x480x256 S-VGA | bytes/ms | N/A | 4208 | - |
| VIDSPEED 3.0 `T` | 800x600x256 S-VGA (suspect) | bytes/ms | N/A | 2314 | - |
| VIDSPEED 3.0 `V` | 1024x768x16 S-VGA (suspect) | bytes/ms | N/A | 2314 | - |
| VIDSPEED 3.0 `X` | 1024x768x256 S-VGA | bytes/ms | N/A | 4195 | - |

N/A means the onboard VGA has no such mode. The S-VGA modes were run with
`SVGAVESA`.

**In short:** writing to video memory is about 5–7 times faster on the XGA
output in every standard VGA mode, including text. A real program gains
less: 3DBench ran 1.4 times faster, probably because much of its time is CPU
work (not measured).

Captures:
3DBench [onboard](../xga-demo/Screenshots/superscape-55sx-onboard-vga.jpg) and
[XGA](../xga-demo/Screenshots/superscape-55sx-xga-1-v1.0.png);
VRAMSPEED [onboard](../xga-demo/Screenshots/vramspeed-55sx-onboard-vga.jpg) and
[XGA](../xga-demo/Screenshots/vramspeed-55sx-xga-1.png);
VIDSPEED [onboard](../xga-demo/Screenshots/vidspeed-55sx-onboard-vga.jpg),
[XGA only](../xga-demo/Screenshots/vidspeed-55sx-xga-only.png),
XGA after `XGAPRIM X` [360x480](../xga-demo/Screenshots/vidspeed-55sx-xga-1.png),
[320x200](../xga-demo/Screenshots/vidspeed-55sx-xga-1-mode-l.png),
[text](../xga-demo/Screenshots/vidspeed-55sx-xga-1-mode-1.png),
[640x480x16](../xga-demo/Screenshots/vidspeed-55sx-xga-1-mode-m.png),
[S-VGA 1](../xga-demo/Screenshots/vidspeed-55sx-vesa-onboard-1.jpg),
[S-VGA 2](../xga-demo/Screenshots/vidspeed-55sx-vesa-onboard-2.jpg), and
[SVGAVESA install](../xga-demo/Screenshots/svgavesa-55sx-install.png).

Notes:

- **XGA only vs `XGAPRIM X`.** With only the XGA monitor connected,
  `VIDSPEED +` completed every standard mode at 3385–3409 bytes/ms, with
  sensible 60 and 70 Hz readings. After `XGAPRIM X` with both monitors
  connected, the same run blanked part of the screen, `M` could not be read
  without `SVGAVESA`, and text mode gave only 1211. The cause is not known.
- **3DBench version.** Only v1.0 gives a fair comparison. Version 1.0c
  reported 175.0 and 174.7 FPS on the onboard VGA and 14.7 FPS on the XGA,
  but the animation looked equally fast on both, and 175 FPS is not plausible
  on a 386SX
  ([onboard](../xga-demo/Screenshots/superscape-55sx-onboard-vga-1.0c.jpg),
  [XGA](../xga-demo/Screenshots/superscape-55sx-xga-1.jpg)). The result
  screens match the examples in
  [Phil's DOS Benchmark Pack](https://www.philscomputerlab.com/dos-benchmark-pack.html).
- **`T` and `V` are suspect.** The XGA-1 has no 800x600 modes, and 1024x768
  needs an 8514-class monitor. Both tests gave exactly 2314, so VIDSPEED may
  not have measured the mode it named.
- **VIDSPEED kHz/Hz** figures are left out of the table. After `XGAPRIM X`
  they varied between modes (for example 15.70 kHz and 39.42 Hz in 360x480);
  with only the XGA monitor they were about 70 Hz in 400-line modes and 60 Hz
  in 480-line modes.

## Technical Notes

| XGA op mode (I/O base + 0) | Meaning |
| --- | --- |
| `00h` | VGA, address decoding disabled |
| `01h` | VGA, address decoding enabled |
| `04h` | Extended graphics |

| Reading | Cold boot, onboard VGA monitor | After `XGAPRIM X` |
| --- | --- | --- |
| XGA op mode | `04h` Extended graphics | `01h` VGA, decode enabled |
| Port 3C3h | `01h` | `01h` |
| Onboard VGA POS 102h | `01h` (enabled) | `01h` (enabled) |
| XGA aperture ctl | `00h` | `00h` |

- With a monitor on the onboard VGA port, the XGA-1 starts in mode `04h`,
  not the `00h` expected from emulator research. Its VGA path does not
  answer, so DOS stays on the onboard VGA.
- The XGA operating mode is the register that moves the display. The other
  readings did not change.
- The onboard VGA reports POS ID `FFFFh` and POS 102h `01h` in system-board
  setup.
- The [XGA demos](../xga-demo/README.md) program the XGA directly and need
  no XGA driver. On exit they leave the XGA in VGA mode, so DOS continues on
  the XGA output.

## Open Questions

- **Does the onboard VGA still answer VGA addresses after `XGAPRIM X`?** It
  no longer shows a picture (white screen), but `XGAPRIM T` could not tell
  whether it still decodes. A direct test would write text while the XGA is
  in mode `00h` and check which monitor shows it.
- **Why is `XGAPRIM X` with two monitors slower and less reliable than the
  XGA-only setup in VIDSPEED?**
- **Does `XGAAIDOS.SYS` load without `XGAPRIM.SYS` when the onboard VGA
  monitor is unplugged?**
- **What does onboard VGA POS ID `FFFFh` mean on the 55 SX?**
- **Does POST error `15201` disappear with the XGA in a slot with the video
  extension connector?**

## Project Layout

| Path | Contents |
| --- | --- |
| `README.md` | This guide |
| `XGA Butterfly demo.zip` | IBM XGA Butterfly demo with `XGAAIDOS.SYS` |
| [`../xga-demo/src/xga_primary.asm`](../xga-demo/src/xga_primary.asm) | `XGAPRIM` source (COM and SYS) |
| `../xga-demo/bin/XGAPRIM.COM`, `XGAPRIM.SYS` | Built `XGAPRIM` |
| [`../xga-demo/Screenshots/`](../xga-demo/Screenshots/) | Captures and photos used in this guide |

## Testing

Useful reports include the setup (which monitors are connected, and whether
`XGAPRIM` or `XGAPRIM.SYS` is used), the `XGAPRIM` status report, and a
photo or capture of each output. Benchmark one setting at a time.

## Credits and License

**By Dag Erik Hagesæter / Retro Erik using Codex in VS Code** ·
[Retro Erik on YouTube](https://www.youtube.com/@RetroErik)

`XGAPRIM` is licensed under
[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/), like the
XGA demo project. IBM's drivers and demos belong to IBM; the
`XGA Butterfly demo.zip` package is a demo IBM distributed freely to XGA
users; it is included for preservation and is not covered by this license. VIDSPEED (John Bridges), VRAMSPEED, and
Superscape 3DBench belong to their respective owners and are not included.
