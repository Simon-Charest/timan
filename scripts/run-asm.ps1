[CmdletBinding()]
param()

# Starts the Windows x86-64 assembly version that build-asm.ps1 made.

$ErrorActionPreference = 'Stop'

$program = Join-Path (Split-Path -Parent $PSScriptRoot) 'build\timan_asm.exe'
if (-not (Test-Path -LiteralPath $program -PathType Leaf)) {
    throw "Not built yet: $program. Run scripts\build-asm.ps1 first."
}

Start-Process -FilePath $program
