<#
.SYNOPSIS
  Generate SparkDAW splash images from the brand icon master.

.DESCRIPTION
  Writes src\gtk2_ardour\resources\SparkDAW-splash.png (400x348) and
  SparkDAW-small-splash.png (100x87). Both are looked up at runtime via
  PROGRAM_NAME "-splash.png", so this fixes both the launch splash and the
  image shown in the About dialog / main menu.
#>
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$Root   = Split-Path -Parent $PSScriptRoot
$Icon   = Join-Path $Root 'assets\brand\sparkdaw-icon.png'
$Font   = Join-Path $Root 'assets\fonts\Inter.ttf'
$OutDir = Join-Path $Root 'src\gtk2_ardour\resources'

if (-not (Test-Path $Icon)) { throw "Icon master missing: $Icon" }

$bg     = [System.Drawing.Color]::FromArgb(255, 0x1C, 0x1F, 0x24)
$border = [System.Drawing.Color]::FromArgb(255, 0x2B, 0x31, 0x38)
$text   = [System.Drawing.Color]::FromArgb(255, 0xD6, 0xDB, 0xE2)
$muted  = [System.Drawing.Color]::FromArgb(255, 0x6F, 0x78, 0x83)

$family = [System.Drawing.FontFamily]::GenericSansSerif
if (Test-Path $Font) {
    try {
        $pfc = New-Object System.Drawing.Text.PrivateFontCollection
        $pfc.AddFontFile($Font)
        if ($pfc.Families.Count -gt 0) { $family = $pfc.Families[0] }
    } catch { Write-Host "Inter font unavailable, using sans-serif" }
}

function Draw-Splash([int]$w, [int]$h, [string]$Out) {
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear($bg)
    $g.DrawRectangle((New-Object System.Drawing.Pen($border)), 0, 0, $w - 1, $h - 1)

    $iconSize = [int]($w * 0.32)
    $ix = [int](($w - $iconSize) / 2)
    $iy = [int]($h * 0.10)
    $img = [System.Drawing.Image]::FromFile($Icon)
    $g.DrawImage($img, $ix, $iy, $iconSize, $iconSize)
    $img.Dispose()

    if ($w -ge 200) {
        $titleFont = New-Object System.Drawing.Font($family, 30, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
        $sf = [System.Drawing.StringFormat]::new()
        $sf.Alignment = [System.Drawing.StringAlignment]::Center
        $g.DrawString('SparkDAW', $titleFont, [System.Drawing.SolidBrush]::new($text),
            [System.Drawing.RectangleF]::new(0, $h * 0.52, $w, 45), $sf)
        $subFont = New-Object System.Drawing.Font($family, 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
        $g.DrawString('music, your way  •  built on Ardour', $subFont, [System.Drawing.SolidBrush]::new($muted),
            [System.Drawing.RectangleF]::new(0, $h * 0.68, $w, 24), $sf)
    }

    $g.Dispose()
    $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "  $([System.IO.Path]::GetFileName($Out)) ($w x $h)"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
Draw-Splash 400 348 (Join-Path $OutDir 'SparkDAW-splash.png')
Draw-Splash 100 87  (Join-Path $OutDir 'SparkDAW-small-splash.png')
Write-Host 'Done. Run tools\build.ps1 to install the new splash images.'
