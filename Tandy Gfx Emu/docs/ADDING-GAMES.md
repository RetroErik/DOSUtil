# Adding games

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

1. Obtain the author's original game files and identify the exact release. Keep
   them unchanged; record all file lengths and SHA256 values. Do not apply the
   demo profile to a similarly named retail file.
2. Run the game on a Tandy reference. Record native mode, all palette operations,
   display-page selection, CRTC start-address changes and retrace dependencies.
   Separate sound writes to C0h from graphics accesses.
3. Locate machine detection: BIOS calls, F000:FFFE, ROM strings and hardware
   probes. Identify which outcomes enable graphics and which enable PSG sound.
4. Prefer a documented/recovered driver boundary. For another AGI release,
   verify its seven jump slots, overlay load address, external helper addresses,
   data variables, font handling, text clear and scroll behavior. These vary.
5. Add a profile with complete file hashes and every expected old/new byte
   sequence. Use a new identifier and a separate output copy. The current
   preparer/launcher intentionally admits only the implemented demo profile;
   extend that explicit selection instead of weakening version checks.
6. For an engine writing packed Tandy memory, patch its source buffer location
   and known presentation/page boundaries. Call `packed_convert` in foreground
   code, or adapt its inner loop for real dirty regions. Do not assume a BIOS
   hook sees direct memory or register accesses. Preserve old/new sprite bounds.
7. Resolve source page and palette changes explicitly. MCGA provides one 64 KB
   linear mode 13h page; use RAM buffers for source pages and copy selected data.
   Port/register emulation must be placed at known game call sites. PCjr requires
   separate page/probe analysis.
8. Keep original C0h sound writes. A future 1E0h/2C0h redirect needs verified
   instruction replacement/thunks, since an immediate-byte OUT cannot encode
   those ports. It is separate from sound synthesis and may add timing overhead.
9. Add meaningful byte-level assembly tests, then compare unchanged Tandy and
   translated VGA/MCGA: static scenes, all colours, sprites, scrolling, palette
   and page changes, timers, sound and clean DOS return. Record emulator build,
   ROM checksums, CPU and raw benchmark data. Label physical tests separately.

Next candidate: an owned full Space Quest I/II or King's Quest I–III AGI release.
No retail game files were supplied during this session, so there is no retail
profile or claim of interactive gameplay compatibility.
