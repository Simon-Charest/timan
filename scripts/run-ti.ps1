[CmdletBinding()]
param(
    [string]$OutputDirectory,
    [string]$FiadDirectory = 'C:\classic99\DSK2',
    [string]$Classic99Exe = 'C:\classic99\classic99.exe'
)

# Starts Classic99 with the three TI-99/4A versions that build-ti.ps1 made: the
# programs are copied to its DSK2 folder and the disk images next to it.

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$buildDirectory = Join-Path $projectRoot 'build'
$classic99Path = [System.IO.Path]::GetFullPath($Classic99Exe)
$classic99Directory = Split-Path -Parent $classic99Path
if (-not (Test-Path -LiteralPath $classic99Path -PathType Leaf)) {
    throw "Classic99 executable not found: $classic99Path"
}
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $OutputDirectory = $classic99Directory
}

$names = 'timan_a99', 'timan_bas', 'timan_xb'
foreach ($name in $names) {
    foreach ($extension in '.tfi', '.dsk') {
        $file = Join-Path $buildDirectory ($name + $extension)
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
            throw "Not built yet: $file. Run scripts\build-ti.ps1 first."
        }
    }
}

New-Item -ItemType Directory -Path $OutputDirectory, $FiadDirectory -Force | Out-Null
foreach ($name in $names) {
    # TI file names are uppercase and have no extension.
    Copy-Item -LiteralPath (Join-Path $buildDirectory "$name.tfi") -Destination (Join-Path $FiadDirectory $name.ToUpperInvariant()) -Force
    Copy-Item -LiteralPath (Join-Path $buildDirectory "$name.dsk") -Destination (Join-Path $OutputDirectory "$name.dsk") -Force
}

$classic99Process = Start-Process -FilePath $classic99Path -WorkingDirectory $classic99Directory -PassThru
$windowDeadline = (Get-Date).AddSeconds(30)
while ($true) {
    $classic99Process.Refresh()
    if ($classic99Process.HasExited) {
        throw 'Classic99 exited before its window was ready.'
    }
    if ($classic99Process.MainWindowHandle -ne [IntPtr]::Zero) {
        break
    }
    if ((Get-Date) -ge $windowDeadline) {
        throw 'Timed out waiting for Classic99 to launch.'
    }
    Start-Sleep -Milliseconds 250
}
