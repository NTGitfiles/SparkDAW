<#
.SYNOPSIS
  Apply the SparkDAW rebrand to the working fork in src\.
  Idempotent: each edit is skipped when the new text is already present.

  Run AFTER tools\bootstrap.ps1. Then run tools\build.ps1 to rebuild.
  Upstream copyright headers are preserved; attribution lives in NOTICE.
#>
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Src  = Join-Path $Root 'src'

function Edit-Text([string]$Rel, [string]$Old, [string]$New) {
    $path = Join-Path $Src $Rel
    $text = [System.IO.File]::ReadAllText($path)
    if ($text.Contains($New) -and -not $text.Contains($Old)) {
        Write-Host "  skip (already applied): $Rel"
        return
    }
    if (-not $text.Contains($Old)) { throw "Anchor not found in $Rel : $Old" }
    $text = $text.Replace($Old, $New)
    [System.IO.File]::WriteAllText($path, $text)
    Write-Host "  edited: $Rel"
}

Write-Host '==> product identity'
Edit-Text 'gtk2_ardour/about.cc' `
    'set_copyright (_("Copyright (C) 1999-2026 Paul Davis\n"));' `
    'set_copyright (_("SparkDAW, based on Ardour\nCopyright (C) 1999-2026 Paul Davis and the Ardour contributors\n"));'
Edit-Text 'gtk2_ardour/about.cc' `
    'set_name (X_("Ardour"));' `
    'set_name (X_("SparkDAW"));'
Edit-Text 'gtk2_ardour/about.cc' `
    'set_website_label (_("http://ardour.org/"));' `
    'set_website_label (_("Based on Ardour"));'

Write-Host '==> executable / wrapper names'
Edit-Text 'gtk2_ardour/wscript' `
    "obj.target    = 'ardour-' + bld.env['VERSION']" `
    "obj.target    = bld.env['PROGRAM_NAME'].lower() + '-' + bld.env['VERSION']"
Edit-Text 'gtk2_ardour/wscript' `
    "'EXECUTABLE'     : 'build/gtk2_ardour/ardour-' + bld.env['VERSION']" `
    "'EXECUTABLE'     : 'build/gtk2_ardour/' + bld.env['PROGRAM_NAME'].lower() + '-' + bld.env['VERSION']"
Edit-Text 'gtk2_ardour/wscript' `
    "obj.target       = 'ardour' + bld.env['MAJOR']" `
    "obj.target       = bld.env['PROGRAM_NAME'].lower() + bld.env['MAJOR']"
Edit-Text 'gtk2_ardour/bundle_env_mingw.cc' `
    '"ardour.exe"), true);' `
    '"sparkdaw-9.10.0.exe"), true);'
Edit-Text 'libs/ardour/wscript' `
    "I18N_PACKAGE = 'ardour'" `
    "I18N_PACKAGE = 'sparkdaw'"

Write-Host '==> default theme'
Edit-Text 'gtk2_ardour/ui_config_vars.inc.h' `
    'UI_CONFIG_VARIABLE (std::string, color_file, "color-file", "dark")' `
    'UI_CONFIG_VARIABLE (std::string, color_file, "color-file", "calmdark")'

$theme = Join-Path $Src 'gtk2_ardour\themes\calmdark-sparkdaw.colors'
if (-not (Test-Path $theme)) {
    Write-Host '  creating calmdark-sparkdaw.colors'
    $text = [System.IO.File]::ReadAllText((Join-Path $Src 'gtk2_ardour\themes\dark-ardour.colors'))
    $text = $text.Replace('theme-name="dark"', 'theme-name="SparkDAW Calm Dark"')
    $map = @{
        'value="3d3d3dff"'  = 'value="1c1f24ff"'
        'value="373737ff"'  = 'value="22262dff"'
        'value="101010ff"'  = 'value="181b20ff"'
        'value="202020ff"'  = 'value="1e2228ff"'
        'value="555555ff"'  = 'value="2b3138ff"'
        'value="000000ff"'  = 'value="14171bff"'
        'value="e5e5e5ff"'  = 'value="a8afb8ff"'
        'value="ccccccff"'  = 'value="8b939dff"'
        'value="ffffffff"'  = 'value="d6dbe2ff"'
        'value="7f7f7fff"'  = 'value="5a626cff"'
        'value="0xf10000ff"' = 'value="7aa2c0ff"'
        'value="f10000ff"'  = 'value="a96b6bff"'
        'value="2e41e6ff"'  = 'value="7aa2c0ff"'
        'value="20b2b2ff"'  = 'value="6998b5ff"'
        'value="3dcc4cff"'  = 'value="6f9c7aff"'
        'value="e58b05ff"'  = 'value="a98f6aff"'
    }
    foreach ($k in $map.Keys) { $text = $text.Replace($k, $map[$k]) }
    [System.IO.File]::WriteAllText($theme, $text)
}

Write-Host '==> brand assets'
$icons = Join-Path $Src 'gtk2_ardour\icons'
$resources = Join-Path $Src 'gtk2_ardour\resources'
if (-not (Test-Path (Join-Path $icons 'SparkDAW.ico'))) {
    Copy-Item (Join-Path $icons 'Ardour.ico') (Join-Path $icons 'SparkDAW.ico')
}
if (-not (Test-Path (Join-Path $resources 'SparkDAW-splash.png'))) {
    Copy-Item (Join-Path $resources 'Ardour-splash.png') (Join-Path $resources 'SparkDAW-splash.png')
}
if (-not (Test-Path (Join-Path $resources 'SparkDAW-small-splash.png'))) {
    Copy-Item (Join-Path $resources 'Ardour-small-splash.png') (Join-Path $resources 'SparkDAW-small-splash.png')
}

Write-Host 'Rebrand applied. Run tools\build.ps1 to rebuild.'
