# QuitKey

A tiny DOS TSR (terminate-and-stay-resident) utility that force-quits foreground
programs without leaving their interrupt hooks behind.

**By Dag Erik Hagesæter / Retro Erik** - [YouTube: Retro Erik](https://www.youtube.com/@RetroErik)

> **Reality check:** QuitKey is useful for many DOS games, but it cannot work
> universally. Games that replace the keyboard or timer interrupt without
> chaining, or consume raw keyboard input themselves, can bypass it completely.
> Supporting those games would require game-specific hooks or another mechanism.

![Platform](https://img.shields.io/badge/Platform-MS--DOS-blue)
![CPU](https://img.shields.io/badge/CPU-8086%2F8088-green)
![Language](https://img.shields.io/badge/Language-NASM%20assembly-orange)

## Overview

Many old CGA-era games have no way to quit back to DOS. QuitKey installs global
**Ctrl+Alt+Q** and **F12** hotkeys that terminate the foreground program and
return to DOS.

| Component | Details |
|-----------|---------|
| **Target platform** | MS-DOS and compatible real-mode DOS |
| **Executable format** | `.COM` TSR |
| **CPU target** | Intel 8086/8088-compatible instructions |
| **Assembler** | NASM |
| **Hotkeys** | Ctrl+Alt+Q and F12 |
| **Resident size** | Small conventional-memory footprint |
| **Detection** | Signature-protected INT 2Fh multiplex handler |

## Features

- Detects hotkeys through raw INT 9 keyboard scans.
- Retries pending quits from INT 16h and the INT 8 timer interrupt.
- Restores timer, keyboard, interrupt, speaker, and video state before exit.
- Rejects duplicate installation.
- Remains resident until reboot.

## Quick Start

### Requirements

- IBM PC compatible running plain real-mode DOS.
- 8086-compatible CPU or newer.
- NASM only when rebuilding from source.

### Build

```text
nasm -f bin quitkey.asm -o QUITKEY.COM
```

### Run

```text
QUITKEY
```

QuitKey prints a loaded message and remains resident. Loading it again is safe
and reports that it is already installed, so it can be called from
`AUTOEXEC.BAT`.

## Usage

```text
QUITKEY          install the TSR
QUITKEY /?       show help and exit without installing
```

Press **Ctrl+Alt+Q** or **F12** to terminate the foreground DOS program. F12 is
the fallback when a game reserves Alt combinations.

## How it works

- Hooks **INT 9** (keyboard IRQ) to watch raw scan codes for Ctrl+Alt+Q and set a
  pending-quit flag, then always chains to the original handler so normal typing is
  unaffected.
- Hooks **INT 16h** (BIOS keyboard services) and **INT 8** (the system timer).
  When the pending-quit flag is set and it's currently safe to call DOS (checked
  via the InDOS/critical-error flags), it issues `INT 21h AH=4Ch` to terminate
  the current program and return to its parent (COMMAND.COM). If DOS is busy,
  the request stays pending and is retried on the next keyboard or timer event.
- Hooks **INT 2Fh** (multiplex interrupt) to detect whether a QuitKey instance is
  already installed, so it won't load twice.
- Before terminating a program, it cleans up after it: silences the PC
  speaker, resets the system timer (INT 8) back to 18.2 Hz, restores the
  INT 8/1Ch vectors and video mode that were active before QuitKey was
  installed, and re-installs its own INT 8/9/16h hooks. This is necessary
  because `INT 21h AH=4Ch` does not restore vectors a program changed (only
  INT 22h/23h/24h are restored automatically) - without this, games that hook
  the timer for music or install their own keyboard handler would leave the
  machine in 40-column mode, with stuck music, or hung the next time an
  interrupt fired into their now-freed memory.

## Limitations

- Programs that replace the hardware keyboard or timer interrupt and fail to
  chain to the previous handler can bypass QuitKey. Fast games are therefore
  still not guaranteed to work.
- No uninstall command; it stays resident until reboot. This matches how it's
  normally used: loaded once from `AUTOEXEC.BAT`.
- Plain real-mode DOS TSR; not aware of DOS extenders or Windows.

## Design Decisions and FAQ

### Are we trying to make one utility work with every game?

No. Some games replace or bypass the keyboard and timer interrupt chains, so
QuitKey never sees the hotkey. Other games run outside normal DOS or overwrite
the state needed to return safely. Supporting all of them with one generic TSR
is unrealistic; those games would need game-specific patches or another method.

### Why do some games bypass QuitKey?

A game can replace INT 9 or INT 8 without chaining to the previous handler, or
consume scan codes directly from port `60h`. If none of QuitKey's interrupt
entry points runs, neither hotkey detection nor termination can begin.

### Why use INT 9, INT 8, and INT 16h?

INT 9 detects raw hotkeys, INT 16h handles normal BIOS keyboard users, and the
INT 8 timer hook retries the pending request for games that do not call INT 16h.
This is the best practical combination for a small generic TSR, but it remains
bypassable by a game that does not chain the original handlers.

### Can QuitKey preserve DOS if a game overwrites it?

Not reliably. Real-mode DOS has no memory protection, and restoring a copy of
DOS alone would not restore matching PSP, interrupt, disk, hardware, stack, and
open-file state. QuitKey only restores selected state before a normal
`INT 21h/AH=4Ch` termination.

### Does loading higher in memory preserve DOS?

Only in limited cases. A game loaded through XMS/EMS/UMB support or a compatible
loader may avoid the conventional-memory area by design. QuitKey cannot force
arbitrary real-mode games to relocate, and a direct write or hard-coded address
can still reach DOS memory.

### Is there a way back to DOS without another boot?

Yes, if DOS and its state are still intact: terminating the foreground process
with `INT 21h/AH=4Ch` returns through its parent to COMMAND.COM. If DOS was
overwritten or the interrupt state is unusable, the reliable options are a
reboot, an emulator snapshot, or a fast reset into a clean DOS environment.

## Will it work with my game?

There's no way to know for certain without trying it, but as a rule of thumb:

- **Tends to work**: slower-paced, menu- or parser-driven games, and simply-coded
  arcade clones. Timer polling also improves compatibility with games that read
  the keyboard hardware directly, provided they still chain the timer interrupt.
  Verified working: Another World, Commando, Monkey Island, PX3, Zaxxon,
  Space Quest 3, Pac-Man, Frogger, Sopwith, Paratrooper.
- **May still fail**: programs that replace INT 8 or INT 9 without chaining to
  the previous handler, or programs with very unusual interrupt and memory
  management. Previously confirmed not working: Hard Hat Mack, Elite, Ironman,
  Space Invaders, Tapper, MS Flight Simulator 3, Prince of Persia, Stunts, Gods,
  California Games 2, Prehistorik 2, and Indiana Jones and the Last
  Crusade. Results are from DOSBox; hardware behavior can differ. Timer-based
  quitting may improve compatibility with some titles, but is not guaranteed.

## Testing

`test/hang.asm` loops through INT 16h, while `test/timerhang.asm` never calls a
keyboard service at all. The latter verifies that the timer IRQ can complete a
pending quit independently of INT 16h.

1. Assemble `quitkey.asm` to `QUITKEY.COM`.
2. Assemble the test programs from the `test` directory.
3. Adjust the host path in `test/quitkey_test.conf` for your machine if needed.
4. Boot DOSBox/DOSBox-X with that configuration.
5. In each fixture, press Ctrl+Alt+Q and verify that DOS returns to the prompt.
6. Repeat with F12 and verify that loading QuitKey twice is reported correctly.

## Project Layout

```text
QUITKEY.COM
quitkey.asm
README.md
test/
  hang.asm
  timerhang.asm
  quitkey_test.conf
```

## Credits and License

By Dag Erik Hagesæter / Retro Erik.

[YouTube: Retro Erik](https://www.youtube.com/@RetroErik)

The project license is not yet specified.
