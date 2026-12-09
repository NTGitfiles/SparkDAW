<#
.SYNOPSIS
  Loosen GTK widget spacing for the SparkDAW calm layout. No compile needed.

  Patches both the source template (gtk2_ardour/clearlooks.rc.in) and the
  installed, substituted rc in the staging prefix so the change is visible
  immediately and persists into the next install.
#>
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$files = @(
    (Join-Path $Root 'src\gtk2_ardour\clearlooks.rc.in'),
    (Join-Path $Root 'build\sparkdaw\share\ardour9\clearlooks.rc')
)
$replacements = @(
    @('GtkTreeView         :: vertical-padding                 = 0',
       'GtkTreeView         :: vertical-padding                 = 6'),
    @('GtkTreeView         :: horizontal-padding               = 0',
       'GtkTreeView         :: horizontal-padding               = 6'),
    @('GtkWidget           :: focus-padding                    = 1',
       'GtkWidget           :: focus-padding                    = 3'),
    @('GtkButton           :: default-border = { 0, 0, 0, 0 }',
       'GtkButton           :: default-border = { 4, 4, 4, 4 }'),
    @('GtkButton           :: default-border                   = { 0, 0, 0, 0 }',
       'GtkButton           :: default-border                   = { 4, 4, 4, 4 }')
)
foreach ($f in $files) {
    if (-not (Test-Path $f)) { Write-Host "skip (missing): $f"; continue }
    $text = [System.IO.File]::ReadAllText($f)
    foreach ($pair in $replacements) {
        $text = $text.Replace($pair[0], $pair[1])
    }
    [System.IO.File]::WriteAllText($f, $text)
    Write-Host "patched: $f"
}
Write-Host 'Done. Restart SparkDAW to apply.'
