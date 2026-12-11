<#
.SYNOPSIS
  Generate the SparkDAW Calm Dark color theme from upstream dark-ardour.colors.

.DESCRIPTION
  Keeps every upstream color NAME and alias intact, replacing only VALUES
  with the SparkDAW token palette. Interaction colors are teal; yellow is
  reserved for the brand icon/splash and is not used in UI chrome.

  Output: src\gtk2_ardour\themes\calmdark-sparkdaw.colors
#>
$ErrorActionPreference = 'Stop'
$Root  = Split-Path -Parent $PSScriptRoot
$Src   = Join-Path $Root 'src\gtk2_ardour\themes'
$Base  = Join-Path $Src 'dark-ardour.colors'
$Out   = Join-Path $Src 'calmdark-sparkdaw.colors'

$palette = @{
    'theme:bg'                 = '1c1f24ff'
    'theme:bg1'                = '22262dff'
    'theme:bg2'                = '181b20ff'
    'theme:contrasting'        = '3e8fd6ff'   # playhead / primary accent
    'theme:contrasting alt'    = '2f6fa8ff'
    'theme:contrasting clock'  = '8b939dff'
    'theme:contrasting less'   = '2f6fa8ff'
    'theme:contrasting selection' = '2f6fa8ff'
    'neutral:background'       = '1e2228ff'
    'neutral:background2'      = '2b3138ff'
    'neutral:backgroundest'    = '14171bff'
    'neutral:foreground'       = 'a8afb8ff'
    'neutral:foreground2'      = '8b939dff'
    'neutral:foregroundest'    = 'd6dbe2ff'
    'neutral:midground'        = '5a626cff'
    'alert:blue'               = '3e8fd6ff'
    'alert:cyan'               = '5a9fd8ff'
    'alert:green'              = '6f9c7aff'
    'alert:greenish'           = '5d7a6aff'
    'alert:orange'             = 'a98f6aff'
    'alert:red'                = 'a96b6bff'
    'alert:ruddy'              = '3a4048ff'   # dark neutral, not pink
    'alert:yellow'             = '2f6fa8ff'   # teal, not amber (one UI accent)
    'widget:bg'                = '2b3138ff'
    'widget:blue'              = '24547fff'
    'widget:blue darker'       = '22262dff'
    'widget:blue lighter'      = '2f6fa8ff'
    'widget:gray'              = '5a626cff'
    'widget:green'             = '4f6d5dff'
    'widget:green darker'      = '2b3138ff'
    'widget:orange'            = '8a6a4aff'
    'widget:ruddy'             = '2f353cff'   # dark neutral
    'widget:yellow'            = '2b3138ff'   # VU outline: quiet border, not yellow
    'pianoroll: velocity'      = '3e8fd6ff'
    'pianoroll: insensitive bender line'     = '3e8fd660'
    'pianoroll: insensitive expression line' = '8b939d60'
    'pianoroll: insensitive modulation line' = '3e8fd660'
    'pianoroll: insensitive pressure line'   = '8b939d60'
    'pianoroll: user1 line'    = '3e8fd660'
    'pianoroll: user2 line'    = '8b939d60'
    'pianoroll: user3 line'    = 'a96b6b50'
}

$meters = @{
    'meter color0' = '3f6b57ff'; 'meter color1' = '4c7d63ff'
    'meter color2' = '5a8f70ff'; 'meter color3' = '6b9a7dff'
    'meter color4' = '9c8a5aff'; 'meter color5' = 'b09a63ff'
    'meter color6' = '9a7a5aff'; 'meter color7' = 'a98860ff'
    'meter color8' = 'a96b6bff'; 'meter color9' = 'b87a7aff'
    'midi meter 52' = '6f9c7aff'; 'midi meter 53' = '8b9a6aff'
    'midi meter 54' = 'a98f6aff'; 'midi meter 55' = 'b57f6aff'
    'midi meter 56' = 'a96b6bff'
}
foreach ($k in $meters.Keys) { $palette[$k] = $meters[$k] }

$sourceLines = Get-Content $Base
$themeLines = foreach ($line in $sourceLines) {
    if ($line -match '<Color name="([^"]+)"\s+value="[^"]+"') {
        $name = $Matches[1]
        if ($palette.ContainsKey($name)) {
            $line = $line -replace 'value="[^"]+"', "value=`"$($palette[$name])`""
        }
    }
    $line
}
$themeLines = $themeLines -replace '<Ardour theme-name="[^"]+"', '<Ardour theme-name="SparkDAW Calm Dark"'
[System.IO.File]::WriteAllLines($Out, $themeLines)
Write-Host "Wrote $Out"
