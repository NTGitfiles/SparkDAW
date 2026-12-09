<#
.SYNOPSIS
  Configure, build and install the SparkDAW fork with the portable toolchain.
  Run tools\bootstrap.ps1 first.
#>
param([int]$Jobs = 8, [string]$Stage = 'sparkdaw', [switch]$Clean)
$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $PSScriptRoot
$MsysDir   = Join-Path $Root 'tools\msys64'
$Bash      = Join-Path $MsysDir 'usr\bin\bash.exe'
$PosixRoot = ($Root -replace '\\', '/') -replace '^([A-Za-z]):', '/$1'
$Prefix    = "$PosixRoot/build/$Stage"

if (-not (Test-Path $Bash)) { throw 'MSYS2 not installed; run tools\bootstrap.ps1 first.' }
if (-not (Test-Path (Join-Path $Root 'src\waf'))) { throw 'src\waf missing; run tools\bootstrap.ps1 first.' }

$env:MSYSTEM = 'UCRT64'
$Configure = "./waf configure --dist-target=mingw --prefix=$Prefix --configdir=share " +
    '--also-include=/ucrt64/include/raptor2 ' +
    '--with-backends=jack,dummy,portaudio --no-dr-mingw --no-execstack ' +
    '--optimize --cxx17 --ptformat --program-name=SparkDAW'
$CleanStep = if ($Clean) { './waf clean && ' } else { '' }
$Command = "cd $PosixRoot/src && export WAF_NO_PREFORK=1 && $CleanStep$Configure && ./waf -j$Jobs && ./waf install"

# waf writes harmless warnings to stderr; PowerShell must not treat them as
# terminating errors or the build dies after configure.
$oldEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
& $Bash -lc $Command 2>&1
$ErrorActionPreference = $oldEap
if ($LASTEXITCODE -ne 0) { throw "SparkDAW build failed (exit $LASTEXITCODE)." }
Write-Host "SparkDAW installed to $Root\build\$Stage"
