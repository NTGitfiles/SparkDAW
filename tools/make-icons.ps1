<#
.SYNOPSIS
  Generate all SparkDAW icon sizes and the Windows .ico from one master PNG.

.DESCRIPTION
  Source:  assets\brand\sparkdaw-icon.png   (export from Affinity here)
  Outputs: src\gtk2_ardour\resources\SparkDAW-icon_<size>px.png
           src\gtk2_ardour\icons\SparkDAW.ico

  Waf installs the PNGs into share/ardour9/icons via PROGRAM_NAME, and the
  generated windows_icon.rc embeds the .ico. Nothing here touches build\.
#>
param([string]$Source = '')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$Root   = Split-Path -Parent $PSScriptRoot
if (-not $Source) { $Source = Join-Path $Root 'assets\brand\sparkdaw-icon.png' }
$ResDir = Join-Path $Root 'src\gtk2_ardour\resources'
$IconDir = Join-Path $Root 'src\gtk2_ardour\icons'
$Product = 'SparkDAW'

if (-not (Test-Path $Source)) {
    throw "Icon master not found: $Source`nExport your Affinity icon there first."
}
foreach ($d in @($ResDir, $IconDir)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

$sizes = @(16, 22, 24, 32, 48, 64, 128, 256, 512)
$pngBytes = @{}
$master = [System.Drawing.Image]::FromFile($Source)
try {
    foreach ($s in $sizes) {
        $bmp = New-Object System.Drawing.Bitmap($s, $s)
        try {
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            try {
                $g.Clear([System.Drawing.Color]::Transparent)
                $g.InterpolationMode = if ($master.Width -ge $s) {
                    [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                } else {
                    [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
                }
                $g.PixelOffsetMode  = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $g.SmoothingMode    = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $g.DrawImage($master, 0, 0, $s, $s)
            } finally { $g.Dispose() }

            $out = Join-Path $ResDir "$Product-icon_${s}px.png"
            $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
            $pngBytes[$s] = [System.IO.File]::ReadAllBytes($out)
            Write-Host "  $Product-icon_${s}px.png"
        } finally { $bmp.Dispose() }
    }
} finally { $master.Dispose() }

# Build a multi-size ICO. Windows Vista+ accepts PNG-compressed entries.
$icoSizes = @(16, 22, 24, 32, 48, 64, 128, 256)
$count = $icoSizes.Count
$header = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter($header)
$bw.Write([uint16]0)          # reserved
$bw.Write([uint16]1)          # type: icon
$bw.Write([uint16]$count)
$offset = 6 + (16 * $count)
foreach ($s in $icoSizes) {
    $bw.Write([byte]$(if ($s -eq 256) { 0 } else { $s }))
    $bw.Write([byte]$(if ($s -eq 256) { 0 } else { $s }))
    $bw.Write([byte]0)        # palette
    $bw.Write([byte]0)        # reserved
    $bw.Write([uint16]1)      # planes
    $bw.Write([uint16]32)     # bit count
    $bw.Write([uint32]$pngBytes[$s].Length)
    $bw.Write([uint32]$offset)
    $offset += $pngBytes[$s].Length
}
$bw.Flush()
$ico = Join-Path $IconDir "$Product.ico"
$fs = [System.IO.File]::Create($ico)
try {
    $header.WriteTo($fs)
    foreach ($s in $icoSizes) { $fs.Write($pngBytes[$s], 0, $pngBytes[$s].Length) }
} finally { $fs.Dispose(); $header.Dispose(); $bw.Dispose() }

Write-Host "Wrote $ico ($((Get-Item $ico).Length) bytes)"
Write-Host 'Done. Run tools\build.ps1 to install the icons into the staging prefix.'
