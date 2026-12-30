#!/usr/bin/env pwsh
# Usage: .\scripts\deploy.ps1
[CmdletBinding()]
param(
    [string]$Server = 'tipi@tipi.local',
    [string]$RemotePath = '/home/tipi/tipi_disk/GAMES/TI-MAN',
    [string]$Xdt99Path = 'C:\xdt99',
    [string]$Python = 'python',
    [string]$Message = 'Deploying TI-Man'
)

# Builds the TMS9900 assembly version (src\TI-Man.a99), commits every local
# change in the repository (message: -Message) and pushes the current branch to
# GitHub, then copies the program to the TIPI. A failed build pushes nothing,
# and a failed push copies nothing.
#
# The copy uses scp, which asks for the password unless an SSH key is set up.
# /home/tipi/tipi_disk is what the TI-99/4A sees as TIPI., so the game is
# TIPI.GAMES.TI-MAN there (Editor/Assembler option 5). If TI-MAN is a folder
# on the TIPI, the program goes into it as TI-MAN_A99.

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$source = Join-Path $projectRoot 'src\TI-Man.a99'
$buildDirectory = Join-Path $projectRoot 'build'
$image = Join-Path $buildDirectory 'TI-MAN_A99.img'
$tifiles = Join-Path $buildDirectory 'TI-MAN_A99.tfi'

foreach ($tool in $Python, 'git', 'scp') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "$tool was not found."
    }
}
New-Item -ItemType Directory -Path $buildDirectory -Force | Out-Null

# --- Build: E/A option 5 image, then the TIFILES format that TIPI reads ---

& $Python (Join-Path $Xdt99Path 'xas99.py') -R -i $source -I (Join-Path $Xdt99Path 'lib') -o $image
if ($LASTEXITCODE -ne 0) { throw "Assembly failed with exit code $LASTEXITCODE." }

& $Python (Join-Path $Xdt99Path 'xdm99.py') -T $image -t -f PROGRAM -n TI-MAN_A99 -o $tifiles
if ($LASTEXITCODE -ne 0) { throw "TIFILES conversion failed with exit code $LASTEXITCODE." }
Write-Host "Built $tifiles"

# --- Push to GitHub ---

Push-Location $projectRoot
try {
    $changes = git status --porcelain
    if ($LASTEXITCODE -ne 0) { throw "git status failed with exit code $LASTEXITCODE." }
    if ($changes) {
        Write-Host '== Committing local changes'
        $changes | ForEach-Object { Write-Host "   $_" }
        git add --all
        if ($LASTEXITCODE -ne 0) { throw "git add failed with exit code $LASTEXITCODE." }
        git commit --quiet -m $Message
        if ($LASTEXITCODE -ne 0) { throw "git commit failed with exit code $LASTEXITCODE." }
    }
    Write-Host '== Pushing to GitHub'
    git push origin HEAD
    if ($LASTEXITCODE -ne 0) { throw "git push failed with exit code $LASTEXITCODE." }
}
finally {
    Pop-Location
}

# --- Copy to the TIPI ---

# TI file names have no extension, so the copy is sent without .tfi.
$temporaryDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ('ti-man-deploy-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
try {
    $program = Join-Path $temporaryDirectory 'TI-MAN_A99'
    Copy-Item -LiteralPath $tifiles -Destination $program
    scp $program "${Server}:$RemotePath"
    if ($LASTEXITCODE -ne 0) { throw "Copying to ${Server}:$RemotePath failed with exit code $LASTEXITCODE." }
}
finally {
    Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
}
Write-Host "Copied to ${Server}:$RemotePath"
