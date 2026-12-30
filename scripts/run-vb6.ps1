[CmdletBinding()]
param()

# Starts the Windows Visual Basic 6 version that build-vb6.ps1 made.

$ErrorActionPreference = 'Stop'

$program = Join-Path (Split-Path -Parent $PSScriptRoot) 'build\timan_vb6.exe'
if (-not (Test-Path -LiteralPath $program -PathType Leaf)) {
    throw "Not built yet: $program. Run scripts\build-vb6.ps1 first."
}

Start-Process -FilePath $program
