# Research sources and evidence ledger

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

Research date: 2026-12-22. Links are references, not instructions to execute
downloaded code. Original game files and third-party material remain unchanged.

| Source | Evidence used and limits |
|---|---|
| [Vincent Joguin](https://vincent.joguin.com/) | Author describes Tand-Em as a DOS PCjr/Tandy 1000 emulator and links alpha 0.55. The linked OldSkool server could not be reached in this session. No downloaded Tand-Em source/binary was inspected, so CPU-core mechanism, MCGA support and performance are unverified. |
| [Historical Tandy file listing](https://groups.google.com/g/comp.sys.tandy/c/hlUY-62ApTM) | Lists TANDM055.ZIP and its sound-emulation feature. Historical catalog evidence, not a current compatibility test. |
| [Computer Emuzone Tandy survey](https://computeremuzone.com/tutorial/32/ordenadores-norteamericanos-de-antano-%28ii%29-tandy-ademas-de-los-commodore-pet-otro-de-los-ordenadores-que-le-hizo-la-competencia-al-apple-ii-fueron-los-tandy-trs-80-que-se-vendieron-entre-1977-y-1982-despues-vendrian-sus-sucesores) | Secondary report says Tand-Em needs a 386 and Tandy BIOS. Do not infer its internal execution technique from that requirement. |
| [Sierra Help demo catalog](https://sierrahelp.com/Misc/Demos.html) | Identifies original AGI demo packs and included games. Its Pack 5 download links returned 404; a mirror was used. |
| [DOS Games Archive, Pack 5](https://www.dosgamesarchive.com/download/sierra-agi-demo-pack-5) | Describes the package as a non-interactive demo containing Space Quest, Donald Duck's Playground, King's Quest III and Leisure Suit Larry. |
| [Pack 5 download page](https://www.dosgamesarchive.com/file/sierra-agi-demo-pack-5/demopac5) | Original ZIP downloaded through its public download link into `research/downloads/demopac5.zip`; SHA256 E1286DA14F637C7E885DE4852B2E1DF02BA0C90DDAAAC20E2C8BBCB9DB577BFA. |
| [Sierra demo version list](https://www.wiki.sierrahelp.com/index.php/Sierra_On-Line_Demo_List) | Catalog identifies Pack 5 interpreter 2.425, independently confirmed in the downloaded AGIDATA.OVL. |
| [IBM PCjr technical reference](https://www.bitsavers.org/pdf/ibm/pc/pc_jr/PCjr_Technical_Reference_Nov83.pdf) | Packed pixel and graphics organization reference. Tandy behavior must still be checked separately. |
| [Tandy MS-DOS technical reference transcription](https://manualzz.com/doc/54837143/tandy-1000-ms-dos-technical-reference-manual) | Two/four 8 KB scanline banks and 16-colour packed formats. Transcription errors are possible; binary behavior and independent byte oracles also used. |
| [PCjr/Tandy memory discussion](https://retrocomputing.stackexchange.com/questions/8485/how-is-the-320x200x16-graphics-mode-mapped-in-the-ibm-pcjr) | Explains the B800h aperture difference and bank patterns. Secondary corroboration. |
| [IBM PS/2 Model 25 technical reference](https://bitsavers.trailing-edge.com/pdf/ibm/pc/ps2/PS2_Model_25_Technical_Reference_Jun87.pdf) | MCGA palette and register reference; standard mode 13h used without EGA/VGA extensions. |
| [86Box MCGA implementation](https://raw.githubusercontent.com/86Box/86Box/master/src/video/vid_mcga.c) | MCGA implementation explicitly has its own register interface; supports treating genuine MCGA as a separate test target. |
| [86Box machine table](https://raw.githubusercontent.com/86Box/86Box/master/src/machine/machine_table.c) | Model 30 8086 MCGA is distinct from Model 30-286 VGA. |
| [86Box PS/2 ISA implementation](https://raw.githubusercontent.com/86Box/86Box/master/src/machine/m_ps2_isa.c) | Machine/ROM selection and internal fixed-disk controller configuration used to resolve a POST setup error. |
| [Retro Erik's public AGI PC1 work](https://github.com/RetroErik/PC1-AGI-Driver-Download) | Related driver-patch precedent. Local PC1 reference was read only. Different hardware, CGA path and interpreter addresses; no claim that its driver is MCGA compatible. |

## Local binary evidence

`demo5-original/` is the unchanged extracted public demo. `jr.dis`, `cga.dis`
and `agi.dis` are NASM disassemblies of those copies. They are research output,
not Sierra source code. `agi.dis` uses file offsets, so CS code offsets require
subtracting the 512-byte MZ header. Data addresses use the interpreter's data
segment and are not shifted by that header subtraction.

The original JR overlay sets BIOS mode 89h, writes 3D8h, packs visual nibbles,
uses a four-bank row table and has a PCjr-only page query. On Tandy identity 2
that PCjr path is skipped. The full interpreter's detection function reads the
BIOS model byte and scans for the five-byte Tandy string. EGA detection otherwise
takes precedence in driver selection, which is why identity alone is insufficient.

## What was not established

No Tand-Em CPU-core implementation was retrieved. No full retail AGI game was
provided. No general scan of all Tandy games, no transparent interception of
arbitrary direct hardware engines, no real PicoMEM sound measurement, and no
physical MCGA/VGA run was performed. These are explicit open items, not inferred
successes from the public demo.
