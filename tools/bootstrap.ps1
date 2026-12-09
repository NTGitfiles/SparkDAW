<#
.SYNOPSIS
  Idempotent, zero-admin bootstrap for the SparkDAW Windows build environment.

.DESCRIPTION
  Installs a private MSYS2/UCRT64 toolchain and all build dependencies entirely
  inside C:\Users\natha\SparkDAW\tools\. Never writes to the registry, %APPDATA%
  or %TEMP%. All downloads are pinned by URL and SHA256.

  Usage (PowerShell, from anywhere):
    & .\tools\bootstrap.ps1

  After this completes, dot-source tools\env.ps1 in new shells, or use the
  VSCode tasks in .vscode\tasks.json.
#>
$ErrorActionPreference = 'Stop'

$Root       = Split-Path -Parent $PSScriptRoot
$Tools      = Join-Path $Root 'tools'
$Cache      = Join-Path $Tools 'cache'
$MsysDir    = Join-Path $Tools 'msys64'
$SrcDir     = Join-Path $Root 'src'
$Bash       = Join-Path $MsysDir 'usr\bin\bash.exe'
$PosixRoot  = ($Root -replace '\\', '/') -replace '^([A-Za-z]):', '/$1'

# --- pinned downloads -------------------------------------------------------
$MsysUrl  = 'https://repo.msys2.org/distrib/x86_64/msys2-base-x86_64-20261120.tar.xz'
$MsysSha  = 'bd267f65e3656706d5e3b27d4f7d6c498e8ee3a54fcc3be200b7079bfc01f74a'
$WafUrl   = 'https://waf.io/waf-2.0.26.tar.bz2'
$WafSha   = 'c33d19c1bdfae1b078edaef2fab19b1bc734294edd4cc005d4881e9d53ed219c'

# --- helpers ---------------------------------------------------------------
function Get-PinnedFile([string]$Url, [string]$Sha, [string]$Name) {
    New-Item -ItemType Directory -Force -Path $Cache | Out-Null
    $out = Join-Path $Cache $Name
    if (-not (Test-Path $out)) {
        Write-Host "Downloading $Name ..."
        Invoke-WebRequest -Uri $Url -OutFile $out -UseBasicParsing -TimeoutSec 600
    }
    $actual = (Get-FileHash -Algorithm SHA256 $out).Hash.ToLowerInvariant()
    if ($actual -ne $Sha) {
        Remove-Item $out -Force
        throw "SHA256 mismatch for $Name (got $actual, expected $Sha)."
    }
    Write-Host "Verified $Name"
    return $out
}

function Invoke-Msys([string]$Command) {
    $env:MSYSTEM = 'UCRT64'
    & $Bash -lc $Command
    if ($LASTEXITCODE -ne 0) { throw "MSYS2 command failed: $Command" }
}

# --- 1. MSYS2 base ----------------------------------------------------------
if (-not (Test-Path $Bash)) {
    $archive = Get-PinnedFile $MsysUrl $MsysSha 'msys2-base-x86_64-20261120.tar.xz'
    Write-Host 'Extracting portable MSYS2 into tools\msys64 ...'
    New-Item -ItemType Directory -Force -Path $Tools | Out-Null
    & tar.exe -xf $archive -C $Tools
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Bash)) {
        throw 'MSYS2 extraction failed.'
    }
    New-Item -ItemType Directory -Force -Path (Join-Path $MsysDir 'home\sparkdaw') | Out-Null
    Invoke-Msys 'export HOME=/home/sparkdaw; pacman-key --init; pacman-key --populate msys2'
    Invoke-Msys 'export HOME=/home/sparkdaw; pacman -Syu --noconfirm'
}

# --- 2. Build dependencies --------------------------------------------------
$Packages = @(
    'git', 'unzip', 'make', 'ninja', 'cmake', 'patch', 'python3', 'gettext', 'tar', 'xz',
    'mingw-w64-ucrt-x86_64-pkgconf', 'mingw-w64-ucrt-x86_64-github-cli',
    'mingw-w64-ucrt-x86_64-{toolchain,boost,boost-libs,glib2,glibmm,libsndfile,curl,' +
        'libarchive,fftw,liblo,taglib,vamp-plugin-sdk,rubberband,aubio,portaudio,' +
        'cairomm,pangomm,jack2,serd,sord,sratom,lilv,lv2,libwebsockets,libusb,' +
        'libjpeg-turbo,lrdf}'
) -join ' '
Write-Host 'Installing build dependencies (idempotent) ...'
Invoke-Msys "export HOME=/home/sparkdaw; pacman -Syu --noconfirm; pacman -S --noconfirm --needed $Packages"

# --- 3. waf 2.0.26 ----------------------------------------------------------
$null = Get-PinnedFile $WafUrl $WafSha 'waf-2.0.26.tar.bz2'
Write-Host 'Generating src\waf ...'
Invoke-Msys "export HOME=/home/sparkdaw; bash $PosixRoot/tools/make-waf.sh"

# --- 4. Environment for this PowerShell session ----------------------------
$env:MSYSTEM         = 'UCRT64'
$env:PATH            = "$MsysDir\ucrt64\bin;$MsysDir\usr\bin;$env:PATH"
$env:PKG_CONFIG_PATH = "$MsysDir\ucrt64\lib\pkgconfig;$MsysDir\ucrt64\share\pkgconfig"
$env:WAF_NO_PREFORK  = '1'

Write-Host ''
Write-Host 'SparkDAW toolchain ready.'
Write-Host 'Next: & .\tools\build.ps1   (configure + build + install)'
