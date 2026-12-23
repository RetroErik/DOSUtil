# By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
param([string]$Nasm = 'nasm', [string]$Python = 'python')
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path bin, tests/results | Out-Null
    & $Nasm -I src/ -f bin src/agi2425.asm -o bin/AGI2425.OVL -l tests/results/agi2425.lst
    if ($LASTEXITCODE) { throw 'Overlay assembly failed' }
    & $Python tools/build_meta.py
    if ($LASTEXITCODE) { throw 'Profile generation failed' }
    & $Nasm -I src/ -f bin src/tge.asm -o bin/TGE.COM -l tests/results/tge.lst
    if ($LASTEXITCODE) { throw 'Launcher assembly failed' }
    & $Nasm -I src/ -f bin src/tgebench.asm -o bin/TGEBENCH.COM -l tests/results/tgebench.lst
    if ($LASTEXITCODE) { throw 'Benchmark assembly failed' }
    Get-FileHash -Algorithm SHA256 bin/* | Format-Table Path,Hash
} finally { Pop-Location }
