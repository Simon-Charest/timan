[CmdletBinding()]
param()

# Starts the Windows VB.NET version that build-vbnet.ps1 made.

$ErrorActionPreference = 'Stop'

$program = Join-Path (Split-Path -Parent $PSScriptRoot) 'build\timan_vbnet.exe'
if (-not (Test-Path -LiteralPath $program -PathType Leaf)) {
    throw "Not built yet: $program. Run scripts\build-vbnet.ps1 first."
}

Start-Process -FilePath $program
