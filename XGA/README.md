# IBM XGA Projects and Research

**Looking for the XGA demo floppy image?**
[Download the revision c floppy image](https://github.com/RetroErik/DOSUtil/releases/download/xga-demos-hwfix-2026-12-05c/XGA-Demos-HwFix_2026-12-05c.img) or read the [release notes](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-05c).
The [December 4 release](https://github.com/RetroErik/DOSUtil/releases/tag/xga-demos-hwfix-2026-12-04) remains available.

This directory contains a working DOS graphics demo, exploratory research, historical project plans, and third-party reference material.

## Folder Layout

| Path | Contents |
| --- | --- |
| [`xga-demo/`](xga-demo/README.md) | The active, runnable XGA demo collection |
| `docs/research/` | Research notes, demo surveys, and XGA comparisons |
| `docs/feasibility/` | Superseded SCI1/SCI1.1 feasibility studies |
| `docs/prompts/` | Archived project prompts |
| `tools/` | One-off helper scripts |
| `From Others/` | Third-party XGA driver and demoscene source material |

## Current Project

The active, runnable project is [Dreams XGA-demo](xga-demo/README.md). Its README is the source of truth for builds, controls, emulator setup, and what has actually been tested. The tested first release is preserved in `xga-demo/versions/v1/`; version 2 is the development copy.

## Research and Reference Notes

- [XGA acceleration targets and demo ideas](docs/research/XGA-ACCELERATION-TARGETS-AND-DEMO-IDEAS.md): general accelerator capabilities and possible workloads; ideas and performance estimates are not benchmark results.
- [SCI2 and XGA research notes](docs/research/SCI2-XGA-RESEARCH-NOTES.md): exploratory notes; the proposed SCI2 integration path has not been verified.
- [Downloaded demo source assessment](docs/research/DOWNLOADED-DEMO-SOURCES-ANALYSIS.md): a historical survey of source packages and possible ports.
- [Hornet demo porting study](docs/research/HORNET-DEMO-PORTING-STUDY.md): a historical assessment of possible effects and porting ideas.
- [XGA vs 8514A](<docs/research/XGA vs 8514A>) and [XGA vs Amiga](<docs/research/XGA vs Amiga>): comparison notes.

## Superseded Feasibility Studies

- [SCI1/SCI1.1 on XGA](docs/feasibility/FEASIBILITY-STUDY-SCI1-XGA-DRIVER.md): the original target premise was invalidated; retain for hardware and driver-interface references.
- [SCI1/SCI1.1 on VESA VGA](docs/feasibility/FEASIBILITY-STUDY-SCI1-VESA-VGA-DRIVER.md): an exploratory alternative study, not an active implementation plan.

## Archived Prompts and Snapshots

- [XGA panorama demo prompt](docs/prompts/CODEX-XGA-DEMO-PROMPT.md) and [Amnesia XGA master prompt](docs/prompts/MASTER-PROJECT-PROMPT-OPUS.md) are historical prompts, not current project instructions. Paths inside them still name the old top-level locations.
- [Version 1 README](xga-demo/versions/v1/README.md) documents the preserved v1 release.

## Tools

[`tools/convert_tasm_to_nasm.py`](tools/convert_tasm_to_nasm.py) is a one-off TASM-to-NASM conversion helper. Its input path is relative to the working directory, so edit it before reuse.

## Third-Party Material

`From Others/` contains external XGA driver and demoscene source material. Its included READMEs belong to those projects; they are not documentation for the DOS demo here.
