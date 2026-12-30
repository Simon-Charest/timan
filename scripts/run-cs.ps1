[CmdletBinding()]
param()

# Starts the Windows C# version that build-cs.ps1 made.

$ErrorActionPreference = 'Stop'

$program = Join-Path (Split-Path -Parent $PSScriptRoot) 'build\timan_cs.exe'
if (-not (Test-Path -LiteralPath $program -PathType Leaf)) {
    throw "Not built yet: $program. Run scripts\build-cs.ps1 first."
}

Start-Process -FilePath $program
