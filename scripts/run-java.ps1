[CmdletBinding()]
param()

# Starts the Java version that build-java.ps1 made. Needs Java 11 or later.

$ErrorActionPreference = 'Stop'

$program = Join-Path (Split-Path -Parent $PSScriptRoot) 'build\timan_java.jar'
if (-not (Test-Path -LiteralPath $program -PathType Leaf)) {
    throw "Not built yet: $program. Run scripts\build-java.ps1 first."
}

# JAVA_HOME first, then the PATH, as in build-java.ps1.
$javaw = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin\javaw.exe' }
if (-not $javaw -or -not (Test-Path -LiteralPath $javaw -PathType Leaf)) {
    $command = Get-Command javaw -ErrorAction SilentlyContinue
    if (-not $command) { throw 'Java was not found. Install Java 11 or later.' }
    $javaw = $command.Source
}

Start-Process -FilePath $javaw -ArgumentList '-jar', "`"$program`""
