# Feasibility and design

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

## Decision

A driver/profile framework is practical. Universal transparent real-mode Tandy
compatibility is not established. The first implementation combines a separate
checksum-verified interpreter patch, a replacement graphics overlay and a small
foreground EXEC launcher. Game CPU instructions execute directly on DOS hardware.

| Approach | Assessment |
|---|---|
| Launcher patches a loaded image | Useful for a known loader/version; requires relocation, memory ownership and overlay lifetime analysis. Not implemented here. |
| Disk patch to a separate copy | Chosen for identity, driver selection, font handling and text clearing. Exact full-file hashes plus byte preconditions. |
| Replacement graphics driver | Chosen for AGI: seven known entry slots and source buffer/rectangle interface. Retains original logic, assets and sound. |
| Ordinary real-mode TSR | BIOS hooks can help BIOS users; polling may help explicitly redirected buffers. Cannot trap arbitrary RAM stores, ROM reads or OUT instructions on an 8086. Not universal. |
| 386 V86 monitor | Could run most instructions directly and trap I/O/mapped pages. Needs 386 protected mode, paging/virtualization, DOS/EMS cooperation and much more timing work. Not an 8088 solution. |
| Full CPU/machine emulator | Broader isolation, but outside this project's preferred direct-execution path. |

Tand-Em is relevant prior work: its author identifies it as a DOS PCjr/Tandy 1000
emulator. The historical download host was unavailable during research. No
unverified claim is made about whether its CPU core interprets instructions or
uses V86 for a particular path. Its existence does not demonstrate that a small
8086 TSR can provide equivalent interception. See [sources](../research/SOURCES.md).

## Initial target and evidence

Sierra AGI Demo Pack 5 reports interpreter version `2.425` in AGIDATA.OVL at file
offset 0AACh. The unchanged public distribution contains a 512-byte JR_GRAF.OVL.
Disassembly establishes seven three-byte near-jump entries, a 160-byte-per-row
internal visual/priority buffer, and dirty-rectangle drawing. Native Tandy mode
09h output repeats each logical AGI pixel twice horizontally. The replacement
preserves those colour indices and doubles them into two mode 13h bytes instead.

This is original Space Quest demonstration artwork and original interpreter
execution. It is neither four-colour CGA palette substitution nor a reimplemented
adventure interpreter. It does not establish full Space Quest retail compatibility.

## Identity and hardware operations

Offsets below are **AGI file offsets**, including its 512-byte MZ header. Exact
patch bytes and original SHA256 values are in `profiles/demo5.json`.

| Original behavior | Translation |
|---|---|
| F000:FFFE model byte FDh identifies PCjr | Known detection function at 420Fh returns Tandy identity 2 instead. No host ROM writes. |
| Scan F000:C000..C3FF for `Tandy` | Same targeted early return bypasses this scan. |
| Graphics detection uses equipment/BIOS information and EGA INT 10h AH=12h | Targeted selector returns display family 0, enabling JR overlay when identity is Tandy. Host EGA auto-detection must not select EGA_GRAF.OVL. |
| Command-line choices can skip detection | Two calls are made unconditional for this profile, keeping the forced identity/output selection coherent. |
| BIOS mode 89h, 3D8h mode write, 3D4h sync displacement | Replacement initializes host with BIOS mode 13h; no original Tandy register writes. Shake delta is consumed but its visual effect is omitted. |
| PCjr-specific BIOS page query in JR driver | Not used: profile identifies as Tandy, not PCjr. Replacement uses a single linear host page. |
| Inverted/stippled glyph uses an extended CGA font buffer | Patch enables AGI's existing INT 43h temporary font mechanism, then restores it after BIOS drawing. |
| BIOS text rectangle clears with a background colour | Two call sites use a bounded linear clear at fixed overlay address 94C0h. BIOS mode 13h's clear behavior differs from Tandy. |
| PSG OUT C0h in AGI | Unchanged, including the original software music sequencing and pitch handling. |

The host BIOS remains installed. Ordinary cursor, character output, video mode
and other BIOS calls still use it. There is no global machine impersonation and
no general INT 10h hook. Other direct ROM signatures, equipment checks, probes
and unrelated register writes require a new analyzed profile.

## Overlay ABI

The overlay is assembled with ORG 9350h, the verified load location for this one
interpreter. All seven entries must be **three bytes**. `jmp strict near` is
required with the tested assembler; jump relaxation otherwise breaks the ABI.

| Relative entry | Function |
|---|---|
| 00h | Initialize host mode and DAC |
| 03h | Restore text mode |
| 06h | Reinitialize and call original helper 5372h |
| 09h | Consume shake delta, visual shake unsupported |
| 0Ch | Draw visual rectangle, source helper 5477h |
| 0Fh | Build 200-entry linear row table |
| 12h | Fill rectangle |
| 170h | Profile-only character-window clear, called by patched interpreter |

For drawing: AH=x, AL=bottom y, BL=width, BH=height, in logical AGI pixels.
Rows are traversed upward. Width/height must be nonzero and coordinates valid,
as established by the original interpreter's callers. Source segment is DS:1305h,
video segment DS:1307h, top offset DS:130Fh and row table DS:1311h. The low source
nibble is visible colour; the high nibble is priority. The driver converts only
the dirty rectangles requested by the interpreter. No full-screen scan is added
to a timer interrupt.

## Packed-format shared converter

`src/packed.inc` accepts DS:SI pointing to an explicitly selected source page,
ES pointing to the 64,000-byte output, and BP=8 or 9. It is a foreground routine
with private CS scratch; callers must serialize it. Segment wrapping is not
supported: the chosen page must fit in the source segment. Other pages are chosen
by supplying another pointer, not by blindly forwarding Tandy page registers.

```text
Mode 09h, 320x200:
  offset = (y & 3) * 8192 + (y >> 2) * 160 + (x >> 1)
  source page requires 32768 bytes, 32000 visible bytes

Mode 08h, 160x200:
  offset = (y & 1) * 8192 + (y >> 1) * 80 + (x >> 1)
  source page requires 16384 bytes, 16000 visible bytes

Even x: high nibble. Odd x: low nibble.
Mode 09h writes one output pixel per source pixel.
Mode 08h writes each source pixel twice horizontally.
```

Tandy and PCjr share these logical packed formats but differ in page placement,
bank controls, hardware registers and the B800h aperture. In particular, PCjr's
B800h window does not provide the Tandy-style full 32 KB alias. A future PCjr
profile must resolve the actual system-RAM page. Current tests of page offsets
validate pointer arithmetic only, not a hardware page-flip implementation.

## MCGA contract, colours and timing

Host operations are BIOS mode 13h, linear A000h memory and DAC ports 3C8h/3C9h.
No EGA planes, VGA pixel mask 3C6h, attribute controller, sequencer, Mode X or
extra display pages are required. The 16-entry palette uses six-bit DAC values
0, 21, 42 and 63, with brown = (42,21,0). Original palette-index identity is
preserved. This profile's original JR driver has fixed colours and one display
page. Arbitrary later palette writes and raster palette effects are unsupported.

The original Tandy display is approximately 60 Hz and standard mode 13h is about
70 Hz. The replacement never uses host retrace as a game clock. Detection-only
status polling is bypassed, the new code does not poll 3DAh, and no PIT state is
changed. AGI's existing timer-driven interpreter/music code remains. Conversion
still consumes CPU time, can delay a game loop, and is not free on an 8088.
Numerical animation and sound-timing equivalence remains an open test item.

## DOS behavior and outstanding work

TGE shrinks its DOS allocation before EXEC, inherits the environment, supplies
the command tail and FCB pointers, and returns the child's exit code. It checks
the patched interpreter and overlay before starting. It saves/restores mode,
display page, cursor shape/position, INT 10h, IRQ0/INT 08h, INT 1Ch and font
vectors INT 1Fh/43h. It does not restore previous screen contents or arbitrary
custom DAC/font data. Normal return and handled EXEC errors are the supported
cleanup paths; a hardware reset or unhandled game crash is not recoverable.

The public demo is a useful first proof but does not complete full interactive
game qualification. Further work needs an owned exact game/version, timing and
sound measurements, screen-shake/text-scroll handling, physical VGA/MCGA and
PicoMEM tests, and hardware palette/page profiles for engines that use them.

The interpreter reuses overlay offsets 1E0h onward as workspace. All executing
code and palette data must end before that offset. The assembler enforces this
boundary. A full-size overlay test with that tail overwritten is required.
