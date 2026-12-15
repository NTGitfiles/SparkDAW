<#
.SYNOPSIS
  Launch the installed SparkDAW with a portable, process-local environment.

.DESCRIPTION
  No registry writes, no %APPDATA%, no system PATH changes. All environment
  edits are made for this process only and restored when the app exits.

  Usage:
    & .\tools\run.ps1
    & .\tools\run.ps1 -Stage sparkdaw-test   # launch a fresh staging install
#>
param([string]$Stage = 'sparkdaw')
$ErrorActionPreference = 'Stop'

$Root    = Split-Path -Parent $PSScriptRoot
$MsysDir = Join-Path $Root 'tools\msys64'
$Prefix  = Join-Path $Root "build\$Stage"
$DataDir = Join-Path $Prefix 'share\sparkdaw9'
$DllDir  = Join-Path $Prefix 'lib\sparkdaw9'
$VampDir = Join-Path $DllDir 'vamp'

# The installed GUI lives under lib/<product>/; older builds may still have
# the upstream name, so accept both but prefer the rebranded executable.
$exe = Get-ChildItem -Path (Join-Path $DllDir 'sparkdaw-*.exe') -ErrorAction SilentlyContinue |
       Sort-Object Name -Descending | Select-Object -First 1
if (-not $exe) {
    $exe = Get-ChildItem -Path (Join-Path $DllDir 'ardour-*.exe') -ErrorAction SilentlyContinue |
           Sort-Object Name -Descending | Select-Object -First 1
}
if (-not $exe) { throw "No SparkDAW executable found in $DllDir. Run tools\build.ps1 -Stage $Stage first." }
$exePath = $exe.FullName

# Keep all user-written state inside the project folder.
$AppData  = Join-Path $Root 'user_data\appdata'
$LocalApp = Join-Path $Root 'user_data\localappdata'
$XdgCfg   = Join-Path $Root 'user_data\config'
$PortableHome = Join-Path $Root 'user_data\home'
foreach ($d in @($AppData, $LocalApp, $XdgCfg, $PortableHome, $VampDir)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

# Save everything we touch so nothing leaks into the caller's environment.
$saved = @{}
foreach ($name in @('PATH', 'APPDATA', 'LOCALAPPDATA', 'XDG_CONFIG_HOME',
                    'HOME', 'GIT_CONFIG_GLOBAL', 'GIT_CONFIG_SYSTEM',
                    'ARDOUR_DATA_PATH', 'ARDOUR_CONFIG_PATH', 'ARDOUR_DLL_PATH',
                    'VAMP_PATH', 'GTK_PATH', 'MSYSTEM', 'UBUNTU_MENUPROXY')) {
    $saved[$name] = [Environment]::GetEnvironmentVariable($name)
}

try {
    $env:MSYSTEM = 'UCRT64'
    # DLLs from UCRT64 plus the private lib dir must be visible to the child.
    $env:PATH = "$($MsysDir)\ucrt64\bin;$DllDir;$env:PATH"

    $env:ARDOUR_DATA_PATH   = $DataDir
    $env:ARDOUR_CONFIG_PATH = $DataDir
    $env:ARDOUR_DLL_PATH    = $DllDir
    $env:VAMP_PATH          = $VampDir
    $env:GTK_PATH           = "$DataDir;$DllDir"
    $env:UBUNTU_MENUPROXY   = ''

    # Redirect config/data writes away from the real user profile.
    $env:APPDATA         = $AppData
    $env:LOCALAPPDATA    = $LocalApp
    $env:XDG_CONFIG_HOME = $XdgCfg
    $env:HOME            = $PortableHome
    $env:GIT_CONFIG_GLOBAL = Join-Path $Root 'user_data\gitconfig'
    $env:GIT_CONFIG_SYSTEM = Join-Path $Root 'user_data\gitconfig-system'

    # The generated shell wrapper assumes the install prefix is the cwd.
    Set-Location $Prefix

    Write-Host "Launching $exePath"
    & $exePath @args
    $code = $LASTEXITCODE
}
finally {
    Set-Location $Root
    foreach ($name in $saved.Keys) {
        [Environment]::SetEnvironmentVariable($name, $saved[$name])
    }
}

exit $code
