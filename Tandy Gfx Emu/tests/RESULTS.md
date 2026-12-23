# Test results — 2026-12-22

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

## Outcome and scope

The prototype runs the native 16-colour Space Quest demonstration from Sierra
AGI Demo Pack 5 / interpreter 2.425 on emulated VGA and **actual MCGA hardware
emulation**, with the game's CPU instructions executing in DOS. A separate
unmodified Tandy 1000 SX run provides the visual reference. This is one exact
non-interactive demo distribution; no full retail game has been qualified.

No physical PC, physical MCGA, PicoMEM or electrical sound output was tested.
Do not convert emulator observations into a physical-hardware claim.

## Environment

| Component | Exact configuration |
|---|---|
| Emulator | Custom 86Box 7.0 test build, identified by the executable SHA256 below |
| Executable SHA256 | `caf5b6cce291bc38faab0f3d9cea7da39c65dedeea125f0c0500ffe388a2fb5b` |
| VGA | AMI 286, 12.5 MHz 80286, 1024 KB configured, IBM VGA |
| MCGA | IBM PS/2 Model 30 **8086**, 8 MHz, 640 KB, internal MCGA, BIOS revision 0 |
| Reference | Tandy 1000 SX, 4.772728 MHz 8088, 640 KB, internal Tandy video |
| Guest OS | MS-DOS 6.22, user's existing 720 KB boot image copied into project-only test floppies |
| Build | NASM 3.01; Python 3.13.1 |
| CPU-level tests | Unicorn 2.1.4, 16-bit instruction execution with independent pixel/service oracles |

The installed stable 86Box 6.0/b9001 does not contain this MCGA model. These
results use the identified custom 7.0 build, not a substituted VGA configuration.
The optional socket automation interface is not enabled in that executable.
Windows screenshots and verified hardware scan-code input were used, together
with a small DOS F9-queue test fixture. Its INT 1Ch handler performs no conversion
or DOS calls. Normal user operation does not install that fixture.

Portable machine templates are published in [configs/](configs/README.md).
Live machine configurations, NVR copies, locally obtained BIOS files and boot
images remain local and are excluded from Git and the distribution ZIP.
Selected raw results are published in `results/`. Host build/ROM fingerprints
are in `results/environment.json`, using relative resource paths.

## Checks and observations

| Check | Result | Evidence and limits |
|---|---|---|
| Original demo file fingerprints | PASS | All original SHA256 values match profile; preparer rechecks input after copying |
| NASM 8086-only assembly | PASS | Three DOS binaries; fixed overlay jump slots and executable size limit enforced |
| 320x200 packed conversion | PASS | 64,000 output bytes, four banks, padding and output guard checked, two source page offsets |
| 160x200 packed conversion | PASS | Two banks and exact horizontal doubling, same byte/guard checks |
| AGI visual/priority conversion | PASS | Full 160x168 rectangle, odd/small rectangles, top offsets; all high priority nibbles discarded |
| AGI fills and text clears | PASS | Independent byte oracle; full/partial windows, brown, last cell and tail-overwrite regression |
| Argument forwarding and errorlevel | PASS | CPU-service tests plus real DOS stub child; internal double spaces preserved; errorlevel 7 returned |
| Normal DOS cleanup | PASS, stub child | Before/after mode and five IVT entries are identical, including a deliberately changed font vector |
| Handled EXEC failure cleanup | PASS, stub child | Missing SIERRA.COM error; same mode/vector snapshot restored |
| VGA demo | OBSERVED | Static logo/menu, readable normal/inverted text, original artwork and animated sequence |
| MCGA demo | OBSERVED | Same target on PS/2 Model 30 8086; BIOS reports display combination code 0Ch |
| Tandy reference | OBSERVED | Unmodified `SIERRA -t`, original 60 Hz display and animated Space Quest scenes |
| All original PSG OUT C0h instructions | UNCHANGED | Binary audit; real PicoMEM sound production/timing not measured |
| Palette/register changes in arbitrary games | NOT QUALIFIED | Selected driver has fixed palette; generic palette/raster interception absent |
| Hardware page flips | NOT QUALIFIED | Selected Tandy path uses one display page; software source-page pointer tests are separate |
| Gameplay/music speed equivalence | NOT MEASURED | Visual animation only; no numerical tick-by-tick game/audio comparison |
| Exiting the actual game to DOS | NOT QUALIFIED | Launcher/stub cleanup and benchmark return tested; no complete game exit walkthrough claimed |
| DOSBox | NO CLAIM | Installed; not used for a successful recorded validation |
| Physical hardware / PicoMEM | NOT TESTED | Needs the author's machines and original retail files |

Raw structured outputs: `results/asm-tests.json`, `launcher-tests.json`,
`dos-integration.json`, `benchmarks.json` and `build-manifest.json`.
DOS integration records are `before.bin`, `after.bin`, `exec-error.bin`,
`launch-dos.txt`, `child-exit.txt` and `missing-child.txt`.

### Reproduce the DOS EXEC fixture

After preparing the exact demo copy, populate `tests/integration-files` with
the current TGE.COM, patched AGI, and AGI2425.OVL renamed JR_GRAF.OVL. Assemble
`tests/stub_child.asm` there as SIERRA.COM and `tests/state.asm` as STATE.COM.
Copy the included `tests/RUNTEST.BAT` there without changing its CP437 bytes or
CRLF line endings.

```text
nasm -f bin tests/stub_child.asm -o tests/integration-files/SIERRA.COM
nasm -f bin tests/state.asm -o tests/integration-files/STATE.COM
python tools/floppy.py OWN720.IMG tests/integration-files tests/integration-dos/FRESH.IMG --command RUNTEST
```

Use an existing authorized 720 KB DOS boot image for OWN720.IMG. The builder
preserves its boot sector and system files. Set the VM's `fdd_01_fn` to the
new image. Integration/benchmark images need writes enabled to capture results;
demo/reference images use the `wp://` prefix. Copy the appropriate portable
template from `tests/configs` into the local VM directory as `86box.cfg`;
adjust its image filename to the image just built. DOS/BIOS files and NVR
contents are private local test dependencies.

## Conversion performance

`TGEBENCH /B` performs 32 full frames per mode with interrupts enabled and no
retrace waits. BIOS ticks are approximately 54.9254 ms. Quantization is about
1.72 ms per frame for this sample size. These are **one-run emulated-machine
baselines**, not physical measurements or game frame rates.

| Emulated host | 320x200 source ticks | ms/full frame | 160x200 source ticks | ms/full doubled frame |
|---|---:|---:|---:|---:|
| 80286 12.5 MHz, IBM VGA | 125 | 214.55 | 101 | 173.36 |
| 8086 8 MHz, MCGA | 195 | 334.70 | 140 | 240.30 |

Raw DOS output is retained in `results/bench-vga.txt` and `bench-mcga.txt`.
Both benchmarks returned to the DOS prompt. Copying/converting a complete screen
on every timer interrupt is too costly on these configurations. This supports
the chosen foreground, game-specific dirty-rectangle approach. The AGI driver
also avoids constructing/unpacking a Tandy intermediate; its actual gameplay
overhead has not been isolated numerically.

## Captures and comparison limits

- `screenshots/READY-VGA.png` and `READY-MCGA.png`: current build captures.
- `screenshots/READY-VGA-PLAY.png` and `READY-MCGA-PLAY.png`: current binaries
  running the Space Quest title sequence after selecting the game and pressing F9.
- `screenshots/REFERENCE-TANDY.png`: unmodified reference menu.
- `screenshots/mcga-animation-r7.png` and `vga-animation-r7.png`: earlier animated
  artwork proof before the final background-clear adjustment.
- `screenshots/tandy-auto.png`: unmodified Tandy Space Quest animation.
- `screenshots/DOS-INTEGRATION.png`: DOS fixture returning to its prompt.

These are visual comparisons at separate times, not synchronized pixel-perfect
animation recordings. The byte-level tests establish colour-index/layout
correctness independently; physical DAC calibration and cycle-exact animation
equivalence are not established. Earlier screenshots with `r*`, `FINAL*` or
`black-screen*` names include failed experiments and remain local. Only the
selected captures listed above are published. The two animation captures
explicitly identified as `*-animation-r7.png` show the earlier working build
before the final background-clear adjustment.

The automated F9-queue fixture is an input aid, not a timing measurement. The
demo may remain at its menu if a queued key arrives during a redraw. For manual
verification, select 1, wait for the highlight, then press F9; press F9 again if
the menu is still present. No successful automatic full test is inferred merely
from having queued the key.

## Problems found and resolved

1. Setting Tandy identity alone still selected the EGA driver on VGA. The profile
   now explicitly selects the JR driver family.
2. Shortened jumps broke AGI's three-byte entry-slot ABI. `strict near` fixes it.
3. Mode 13h uses the INT 43h font pointer for the synthesized inverse glyph;
   the Tandy path's legacy font setup produced repeated wrong characters.
4. Host BIOS text-window clear behavior differed from Tandy. Known call sites
   now use a foreground linear fill.
5. AGI reuses the final 32 overlay bytes as workspace. A first text-clear helper
   extended into that region and hung. It now fits below 1E0h; the build and CPU
   tests enforce that boundary, including overwriting the tail during testing.
6. A cold PS/2 Model 30 VM reported 1790 fixed-disk error with an empty internal
   controller. Setting `hdc_1 = none` removed the unrelated POST block.
7. Test floppy construction initially used nonstandard/repacked geometry and
   incomplete freed chains. Final tests preserve the existing 720 KB boot BPB
   and system files and verify every inserted file.

## Remaining acceptance work

An exact owned interactive Tandy game/version is still needed. Test full
gameplay, text scrolling, any used palette/page changes, shake, clean game exit,
long-duration game/music timing, and physical VGA/MCGA with PicoMEM at C0h.
Source mode 08h is currently a shared-library/self-test target, not a second
qualified game. There is no universal Tandy/PCjr compatibility claim.
