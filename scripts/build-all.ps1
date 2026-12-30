[CmdletBinding()]
param()

# Builds every version that needs building, without starting any. A failed
# build does not stop the others; the exit code is 1 if any failed. The Python,
# PHP, JavaScript and VBScript versions run straight from their source.

$ErrorActionPreference = 'Stop'

$results = foreach ($name in 'ti', 'asm', 'cs', 'java', 'vbnet', 'vb6') {
    Write-Host "== $name"
    $result = 'OK'
    try {
        & (Join-Path $PSScriptRoot "build-$name.ps1") | Out-Host
    }
    catch {
        $result = 'FAILED'
        Write-Host $_ -ForegroundColor Red
    }
    [pscustomobject]@{ Version = $name; Result = $result }
}

$results | Format-Table -AutoSize | Out-Host
if ($results.Result -contains 'FAILED') { exit 1 }
