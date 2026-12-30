[CmdletBinding()]
param()

# Starts the Python version. Needs Python 3 and Pygame 2.

python (Join-Path (Split-Path -Parent $PSScriptRoot) 'src\timan.py')
exit $LASTEXITCODE
