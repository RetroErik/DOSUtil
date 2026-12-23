TANDY GFX EMU - CONCEPTUAL DOS DEMO

By Dag Erik Hages‘ter / Retro Erik using Codex in VS Code
https://www.youtube.com/@RetroErik

A conceptual demo to test whether a game written for native Tandy
16-colour graphics can run on VGA/MCGA PCs. Research indicates that
this is technically possible using game-specific patches and drivers.

This build supports one exact PUBLIC, NON-INTERACTIVE game demo:
Sierra AGI Demo Pack 5 (1987), interpreter 2.425, Space Quest sequence.
It is not verified support for full Space Quest or other retail games.

PURPOSE AND PRACTICAL NEED
The practical need for dedicated Tandy graphics translation is limited.
Many Tandy-capable games also support EGA or VGA; others offer CGA
composite graphics. Dag Erik Hages‘ter / Retro Erik has already developed
CGA Composite to VGA for displaying CGA composite graphics on VGA PCs:
https://github.com/RetroErik/CGA-Composite-to-VGA

This project is a feasibility experiment for one native Tandy path.
General Tandy compatibility would require further per-game work.
Research and design notes: research/SOURCES.md and docs/DESIGN.md.

REQUIREMENTS
640 KB DOS PC with VGA or MCGA. New code uses 8086 instructions.
MS-DOS 6.22 tested in 86Box; DOS 3.3+ intended.
PicoMEM Tandy sound at C0h is optional for graphics, needed for sound.
Physical hardware and actual PicoMEM audio have NOT been verified.

RUN
Use the separate prepared demo folder. From that DOS directory:
  TGE
  TGE /M
  TGE /V -t
  TGE /?
Press 1 to select Space Quest, wait for the highlight, then press F9.
No new game hotkeys are installed.
/M and /V override host detection, not hardware capabilities.
The profile always selects its Tandy graphics/sound identity.
AUTODEMO.COM selects Space Quest after about 90 seconds, then queues F9.

SELF-TEST / BENCHMARK
  TGEBENCH
  TGEBENCH /B > BENCH.TXT
With no arguments, press a key after each source-mode image.
The benchmark performs 32 full conversions for each packed mode.
Time uses BIOS ticks, about 18.2065 ticks/second. Avoid midnight.
There are no PIT changes or retrace waits. Interrupts remain enabled.
These full-frame costs are NOT the AGI dirty-rectangle frame rate.

PREPARE / BUILD ON A MODERN PC
Use NASM and Python. See README.md for full instructions and sources.
  .\BUILD.PS1
  python tools/prepare.py research/demo5-original run/ANOTHER
Output must be new, separate, and inside this project.
All original files are SHA256 checked; unknown versions are refused.
The DOS launcher also checks critical patched file sizes and CRCs.
Copy the prepared directory to the DOS PC; run TGE from that directory.
Python, NASM and development test dependencies are not needed in DOS.
The build itself uses pinned profile data and needs no original game.
For development tests, install requirements-dev.txt and provide the
unchanged demo files in research/demo5-original/.

RESTORE / BACKUPS
Original files are never overwritten. Use the untouched original folder
to restore the original game. Discard only the separate prepared copy
to undo this patch. PATCHLOG.JSON records original and patched hashes.
Do not copy this overlay into unrelated games or AGI versions.

WHAT IT DOES
Original game CPU instructions execute directly. The graphics overlay
expands the native 16-colour AGI artwork into 320x200 BIOS mode 13h.
The shared converter also handles packed Tandy 320x200x16 (four banks)
and 160x200x16 (two banks, doubled horizontally).
Host video BIOS initialization stays usable. MCGA needs no EGA planes,
VGA register tricks, Mode X or extra hardware display pages.
Original PSG OUT C0h code is unchanged. No sound is synthesized.

LIMITS
One non-interactive demo profile. No general TSR interception.
No full retail game profile; exact owned game files are still needed.
No PCjr identity profile, screen shake, arbitrary palette/register
interception, hardware page flips, screenshots hotkey or sound redirect.
Text scrolling and numerical game/sound timing remain unqualified.
Host mode 13h stays at about 70 Hz; no new retrace timing is introduced.
Slow CPUs can still lose game performance to conversion work.
Only normal returns and handled EXEC errors have cleanup support.
Previous screen contents and arbitrary custom fonts/DACs are not saved.

FILES / TESTS
bin/ contains the DOS binaries; src/ contains NASM source.
profiles/ contains exact supported checksums and patch offsets.
docs/ contains design, compatibility and adding-games instructions.
tests/configs/ contains portable 86Box setup templates and instructions.
tests/RESULTS.md separates emulator, CPU-simulation and physical tests.
README.md contains clickable sources, results and screenshots.
New source is MIT licensed. Sierra, IBM, DOS and third-party files
retain their original ownership and terms. They are not in the ZIP.

SOURCE / BINARY PACKAGE
  python tools/finalize.py
Creates dist/TGE-0.1-concept-demo.zip without original game/DOS/ROM files.
Existing archives are preserved. Use --output to choose a new filename.
Use --verify-demo to also check local original and prepared game copies.
