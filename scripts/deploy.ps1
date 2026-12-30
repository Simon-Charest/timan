#!/usr/bin/env pwsh
# Usage: .\scripts\deploy.ps1
[CmdletBinding()]
param(
    [string]$EnvFile = (Join-Path (Split-Path -Parent $PSScriptRoot) '.env'),
    [string]$RemotePath = '/home/tipi/tipi_disk/GAMES/TIMAN',
    [string]$Xdt99Path = 'C:\xdt99',
    [string]$Python = 'python',
    [string]$Message = 'Deploying TI-Man'
)

# Builds the TMS9900 assembly version (src\TI-Man.a99), commits every local
# change in the repository (message: -Message) and pushes the current branch to
# GitHub, then copies the program to the TIPI. A failed build pushes nothing,
# and a failed push copies nothing.
#
# The TIPI's HOST, PORT, LOGIN_NAME and PASSWORD come from .env, which Git
# ignores; copy .env.example to .env and fill it in. PORT may be left empty
# (22), and so may PASSWORD, in which case scp uses an SSH key or asks for it.
# The TIPI's host key must already be known: connect once with ssh to accept it.
# /home/tipi/tipi_disk is what the TI-99/4A sees as TIPI., so the game is
# TIPI.GAMES.TIMAN there (Editor/Assembler option 5). If TIMAN is a folder
# on the TIPI, the program goes into it as TIMAN_A99.

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$source = Join-Path $projectRoot 'src\TI-Man.a99'
$buildDirectory = Join-Path $projectRoot 'build'
$image = Join-Path $buildDirectory 'timan_a99.img'
$tifiles = Join-Path $buildDirectory 'timan_a99.tfi'

foreach ($tool in $Python, 'git', 'scp') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "$tool was not found."
    }
}
New-Item -ItemType Directory -Path $buildDirectory -Force | Out-Null

# --- Read the TIPI connection settings ---

if (-not (Test-Path -LiteralPath $EnvFile -PathType Leaf)) {
    throw "Settings file not found: $EnvFile. Copy .env.example to .env and fill it in."
}
$settings = @{}
foreach ($line in Get-Content -LiteralPath $EnvFile) {
    if ($line -match '^\s*([A-Za-z_]+)\s*=\s*(.*?)\s*$') {
        $settings[$Matches[1]] = $Matches[2] -replace '^(["''])(.*)\1$', '$2'
    }
}
foreach ($name in 'HOST', 'LOGIN_NAME') {
    if (-not $settings[$name]) { throw "$name is not set in $EnvFile." }
}
$port = if ($settings['PORT']) { $settings['PORT'] } else { '22' }
$server = "$($settings['LOGIN_NAME'])@$($settings['HOST'])"

# --- Build: E/A option 5 image, then the TIFILES format that TIPI reads ---

& $Python (Join-Path $Xdt99Path 'xas99.py') -R -i $source -I (Join-Path $Xdt99Path 'lib') -o $image
if ($LASTEXITCODE -ne 0) { throw "Assembly failed with exit code $LASTEXITCODE." }

& $Python (Join-Path $Xdt99Path 'xdm99.py') -T $image -t -f PROGRAM -n TIMAN_A99 -o $tifiles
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
$temporaryDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ('timan-deploy-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
$askpassVariables = 'SSH_ASKPASS', 'SSH_ASKPASS_REQUIRE', 'TIMAN_PASSWORD'
$savedEnvironment = @{}
foreach ($name in $askpassVariables) { $savedEnvironment[$name] = [Environment]::GetEnvironmentVariable($name) }
try {
    $scpOptions = @('-P', $port, '-o', 'StrictHostKeyChecking=yes')
    if ($settings['PASSWORD']) {
        # scp gets the password by running this helper, which reads it from the
        # environment, so it is never on a command line or in another file.
        $askpass = Join-Path $temporaryDirectory 'askpass.cmd'
        Set-Content -LiteralPath $askpass -Encoding Ascii -Value '@powershell -NoProfile -Command "[Console]::Out.Write($env:TIMAN_PASSWORD)"'
        $env:SSH_ASKPASS = $askpass
        $env:SSH_ASKPASS_REQUIRE = 'force'
        $env:TIMAN_PASSWORD = $settings['PASSWORD']
        $scpOptions += '-o', 'NumberOfPasswordPrompts=1'
    }
    $program = Join-Path $temporaryDirectory 'TIMAN_A99'
    Copy-Item -LiteralPath $tifiles -Destination $program
    scp @scpOptions $program "${server}:$RemotePath"
    if ($LASTEXITCODE -ne 0) { throw "Copying to ${server}:$RemotePath failed with exit code $LASTEXITCODE." }
}
finally {
    foreach ($name in $askpassVariables) { [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name]) }
    Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
}
Write-Host "Copied to ${server}:$RemotePath"
