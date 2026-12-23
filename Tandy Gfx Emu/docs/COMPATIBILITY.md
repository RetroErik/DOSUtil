# Compatibility

By Dag Erik Hagesæter / Retro Erik using Codex in VS Code

| Target | Interpreter | VGA | Genuine MCGA emulation | Physical hardware |
|---|---|---|---|---|
| Sierra AGI Demo Pack 5, Space Quest sequence (non-interactive, 1987) | 2.425 | Animated sequence observed | Animated sequence observed, IBM PS/2 Model 30 8086 | Not tested |
| Full Space Quest I/II or another retail game | Any | Not qualified; original files needed | Not qualified | Not tested |
| PCjr identity / arbitrary direct-hardware game | Any | Unsupported | Unsupported | Not tested |

## Exact original files

The original ZIP SHA256 is `e1286da14f637c7e885de4852b2e1df02ba0c90ddaaac20e2c8bbcb9db577bfa`.

| File | Bytes | SHA256 |
|---|---:|---|
| `AGI` | 38400 | `c1654b8b50f518e1a8144bdd1789b43282045b9f91aeb57fb4b9326d5fccb6f7` |
| `AGIDATA.OVL` | 7680 | `f9063f6a586dd450a6f2ad5a35b7038ca6fb70d8dbce1cf7eb91309275da1ec9` |
| `CGA_GRAF.OVL` | 1024 | `63cecaae46bf521748937ad693f5f29b73ceef8e09b0abe857e0e5fc7aa18cf5` |
| `EGA_GRAF.OVL` | 1024 | `30498215fa06cf0b35dfae296e55c1a0732bc9e95885e9f75033ada8537c5821` |
| `HGC_FONT` | 3072 | `d670b9ad81492f6894481553a0b71d4ffb16c60dfb8868a47ae8ab5207fb06fa` |
| `HGC_GRAF.OVL` | 1536 | `894b28c8dd70d6e18b992b0b636d87e6e9b781040d0fae273b527e4fd9cd5eb0` |
| `HGC_OBJS.OVL` | 1024 | `b944aad96155a20a731610c54146ad5719c43ea95b2654accbd7ab8c6d116aa4` |
| `IBM_OBJS.OVL` | 512 | `fb7fa58c3f9e991e7e72433515e949d062aa867bcbc5fe7b0f6ad8a02bc03ddf` |
| `JR_GRAF.OVL` | 512 | `20ee682e24cd0eee2194d956dbddee06463df64e53c85efb66a518e9c02787e2` |
| `LOGDIR` | 300 | `274e202f746dcc27d0128996804bb8dd84b66dbeeea1d656cd579e7dcb6a90e3` |
| `OBJECT` | 8 | `e44f10db5325edfa883a5a1fc02646239ee4b628a82c94f5bb60937e40efa3f9` |
| `PICDIR` | 300 | `75b929251c512d4d3e8c826a9f708a76ba8d11a5c9136fa9871709e020da848a` |
| `SIERRA.COM` | 2080 | `69517602cdce8015874cdb8ca9960bc24d388604b4422b706aaff780516d6f3a` |
| `SNDDIR` | 186 | `70fb5a73c1f18358cf3e437e2dc7fab1dec3f7068ded730b48de0d4eaf920e96` |
| `VIEWDIR` | 696 | `bc02298dc7ef027154f7afc8f6d06c4ffbda30fe698ba180e1e20af86f48e513` |
| `VOL.0` | 170742 | `2053c98de2695ac9de3cb759d1b99c14e352d99eed3a4227a09b7f9db125651a` |
| `WORDS.TOK` | 69 | `6c7456ae306ad62ed6be4d3442f03d853e66c773661dcad79ae4b2f0152ccdec` |

## Current binaries

| File | Bytes | SHA256 |
|---|---:|---|
| `AGI2425.OVL` | 512 | `1047c78b1fd7c0adf88e1c1615b59f733914ad444c1ec7cf86a3b4c36a2103b2` |
| `TGE.COM` | 2056 | `eda07e0f5537880b07699f1176becd59724c8fdfdd79163da3ba83f56960c5b0` |
| `TGEBENCH.COM` | 33717 | `c9429f304475b69d49a3100cf04623e8ce4ed5bdc0656e61e11a0fcb6ebafa7f` |

All original files are checked before preparing a copy. Runtime CRC/length checks
cover the patched AGI and replacement JR_GRAF.OVL. See the generated
`PATCHLOG.JSON` for the prepared-copy hashes. This is one distribution,
not a family-wide AGI compatibility claim.
