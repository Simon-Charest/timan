[CmdletBinding()]
param()

# Opens the JavaScript version in the default browser.

$ErrorActionPreference = 'Stop'

$page = Join-Path (Split-Path -Parent $PSScriptRoot) 'src\timan.html'
if (-not (Test-Path -LiteralPath $page -PathType Leaf)) {
    throw "Page not found: $page"
}

Start-Process -FilePath $page
