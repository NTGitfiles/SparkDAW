# Dot-source this from a new PowerShell shell to get the SparkDAW toolchain env:
#   . .\tools\env.ps1
$Root    = Split-Path -Parent $PSScriptRoot
$MsysDir = Join-Path $Root 'tools\msys64'

$env:MSYSTEM         = 'UCRT64'
$env:MINGW_PREFIX    = '/ucrt64'
$env:MINGW_PACKAGE_PREFIX = 'mingw-w64-ucrt-x86_64'
$env:PATH            = "$MsysDir\ucrt64\bin;$MsysDir\usr\bin;$env:PATH"
$env:PKG_CONFIG_PATH = "$MsysDir\ucrt64\lib\pkgconfig;$MsysDir\ucrt64\share\pkgconfig"
$env:WAF_NO_PREFORK  = '1'

# Portable git: keep all config/home inside the project, never %USERPROFILE%.
$PortableHome = Join-Path $Root 'user_data\home'
New-Item -ItemType Directory -Force -Path $PortableHome | Out-Null
$env:HOME              = $PortableHome
$env:XDG_CONFIG_HOME   = Join-Path $Root 'user_data\config'
$env:GIT_CONFIG_GLOBAL = Join-Path $Root 'user_data\gitconfig'
$env:GIT_CONFIG_SYSTEM = Join-Path $Root 'user_data\gitconfig-system'
