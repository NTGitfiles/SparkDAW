<#
.SYNOPSIS
  Regenerate brand assets and install them WITHOUT compiling any C++.

.DESCRIPTION
  Use this after editing icons, splash images or themes. It runs
  make-icons.ps1 + make-splash.ps1, then waf's install step only
  (no configure, no compile, no link). Typically a few seconds.

  C++ source changes still need tools\build.ps1 (incremental).
#>
# Install targets the prefix from the last successful configure (build\sparkdaw).
$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $PSScriptRoot
$MsysDir   = Join-Path $Root 'tools\msys64'
$Bash      = Join-Path $MsysDir 'usr\bin\bash.exe'
$PosixRoot = ($Root -replace '\\', '/') -replace '^([A-Za-z]):', '/$1'

& (Join-Path $PSScriptRoot 'make-icons.ps1') 2>&1
& (Join-Path $PSScriptRoot 'make-splash.ps1') 2>&1

$env:MSYSTEM = 'UCRT64'
$oldEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
& $Bash -lc "cd $PosixRoot/src && export WAF_NO_PREFORK=1 && ./waf install" 2>&1
$ErrorActionPreference = $oldEap
if ($LASTEXITCODE -ne 0) { throw "waf install failed (exit $LASTEXITCODE)." }
Write-Host 'Assets installed to the configured prefix (no compile).'
