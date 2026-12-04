# Draws the Manna screens (as laid out by the firmware) and puts them into the device mockup photo.
# Usage (in Project-Manna):  powershell -ExecutionPolicy Bypass -File tools\make_screens.ps1
# Output: docs\images\screen-*.png (the 250 x 122 screen, 4x) and docs\images\device-*.jpg (in the mockup, web size).
param(
  [string]$Root = (Split-Path $PSScriptRoot -Parent),
  [string]$Mockup = "",
  [int]$S = 4
)
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
if (-not $Mockup) { $Mockup = Join-Path $Root 'docs\images\mockup.png' }
$out = Join-Path $Root 'docs\images'
$W = 250; $H = 122

$ink = [System.Drawing.Color]::Black
$paper = [System.Drawing.Color]::White

function New-Screen {
  $bmp = New-Object System.Drawing.Bitmap ($W * $S), ($H * $S)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.Clear($paper)
  return @($bmp, $g)
}
# Fonts close to the firmware's U8g2 fonts (helvR12 / helvB12 / helvR14 / 5x8)
function F([float]$px, [string]$style = 'Regular', [string]$family = 'Arial') {
  New-Object System.Drawing.Font $family, ($px * $S), ([System.Drawing.FontStyle]$style), ([System.Drawing.GraphicsUnit]::Pixel)
}
$menuFont = F 15; $menuBold = F 15 'Bold'; $readFont = F 15; $smallFont = F 8 'Regular' 'Consolas'; $batFont = F 10 'Regular' 'Consolas'
function Ascent($font) { $font.Size * $font.FontFamily.GetCellAscent($font.Style) / $font.FontFamily.GetEmHeight($font.Style) }
function TextW($g, $font, $text) {
  $fmt = [System.Drawing.StringFormat]::GenericTypographic
  $g.MeasureString($text, $font, 100000, $fmt).Width
}
# Draw text with its baseline at y (screen pixels)
function Txt($g, $font, $text, [float]$x, [float]$baseY, $color = $ink) {
  $fmt = [System.Drawing.StringFormat]::GenericTypographic
  $brush = New-Object System.Drawing.SolidBrush $color
  $g.DrawString($text, $font, $brush, ($x * $S), ($baseY * $S - (Ascent $font)), $fmt)
  $brush.Dispose()
}
function Rect($g, $x, $y, $w, $h, [bool]$fill) {
  if ($fill) { $g.FillRectangle((New-Object System.Drawing.SolidBrush $ink), $x * $S, $y * $S, $w * $S, $h * $S) }
  else { $p = New-Object System.Drawing.Pen $ink, $S; $g.DrawRectangle($p, $x * $S + $S / 2, $y * $S + $S / 2, ($w - 1) * $S, ($h - 1) * $S); $p.Dispose() }
}
# Header like drawSectionHeader(): bold title, battery top right, line under it. Returns first row baseline.
function Header($g, $title, $pct = 85) {
  Txt $g $menuBold $title 6 16
  $xi = $W - 6 - 18 - 2
  Rect $g $xi 2 18 9 $false
  Rect $g ($xi + 18) 4 2 5 $true
  Rect $g ($xi + 1) 3 ([int](16 * $pct / 100)) 7 $true
  $t = "$pct%"
  Txt $g $batFont $t ($xi - 4 - (TextW $g $batFont $t) / $S) 10
  Rect $g 6 20 ($W - 12) 1 $true
  return 37
}
function Save($pair, $name) {
  $pair[1].Dispose()
  $path = Join-Path $out "screen-$name.png"
  $pair[0].Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $pair[0].Dispose()
  return $path
}

$shots = [ordered]@{}

# 1. Sleep screen: the real bitmap from the firmware
$hdr = Get-Content (Join-Path $Root 'firmware\HeltecV1_2_Manna\manna_sleep_icon.h') -Raw
$body = $hdr.Substring($hdr.IndexOf('{', $hdr.IndexOf('[')) + 1)
$bytes = [regex]::Matches($body, '0x[0-9a-fA-F]{2}') | ForEach-Object { [Convert]::ToByte($_.Value.Substring(2), 16) }
$p = New-Screen
for ($y = 0; $y -lt $H; $y++) { for ($x = 0; $x -lt $W; $x++) {
  if ((($bytes[$y * 32 + [Math]::Floor($x / 8)] -shr ($x % 8)) -band 1) -eq 0) { $p[1].FillRectangle((New-Object System.Drawing.SolidBrush $ink), $x * $S, $y * $S, $S, $S) }
} }
$shots['sleep'] = Save $p 'sleep'

# 2. Main menu
$p = New-Screen; $g = $p[1]
$y = Header $g 'Manna'
$rows = @(@('+ Bible', 10, $true), @('Bookmarks', 12, $false), @('Device', 12, $false), @('Upload', 12, $false))
foreach ($r in $rows) { Txt $g ($(if ($r[2]) { $menuBold } else { $menuFont })) $r[0] $r[1] $y; $y += 16 }
$shots['menu'] = Save $p 'menu'

# 3. Book list (Bible folder open, John selected)
$p = New-Screen; $g = $p[1]
$y = Header $g 'Manna'
foreach ($r in @(@('Mark', $false), @('Luke', $false), @('John', $true), @('Acts', $false), @('Romans', $false))) {
  Txt $g ($(if ($r[1]) { $menuBold } else { $menuFont })) $r[0] 20 $y; $y += 16
}
$shots['books'] = Save $p 'books'

# 4. Chapter grid (John, chapter 3 selected)
$p = New-Screen; $g = $p[1]
$top = (Header $g 'John - Chapter') - 12
$cw = [Math]::Floor(238 / 8); $ch = [Math]::Floor(($H - $top) / 5)
for ($i = 0; $i -lt 21; $i++) {
  $cx = 6 + ($i % 8) * $cw; $cy = $top + [Math]::Floor($i / 8) * $ch
  $sel = ($i -eq 2)
  if ($sel) { Rect $g ($cx + 1) ($cy + 1) ($cw - 2) ($ch - 2) $true }
  $t = "$($i + 1)"
  Txt $g $menuBold $t ($cx + ($cw - (TextW $g $menuBold $t) / $S) / 2) ($cy + ($ch + 11) / 2) ($(if ($sel) { $paper } else { $ink }))
}
$shots['chapters'] = Save $p 'chapters'

# 4b. Upload / WiFi screen, laid out like startUploadMode() (example WiFi name)
$p = New-Screen; $g = $p[1]
$y = Header $g 'Upload'
foreach ($r in @(@('Wi-Fi', $true, 14), @('MANNA-1A2B3C', $false, 16), @('Password', $true, 14), @('mannaread', $false, 16), @('Open', $true, 14), @('http://192.168.4.1', $false, 0))) {
  Txt $g ($(if ($r[1]) { $menuBold } else { $menuFont })) $r[0] 6 $y; $y += $r[2]
}
$shots['wifi'] = Save $p 'wifi'

# 5. Verse page (John 3:16...), laid out like readPageFromFile()
$book = Join-Path $Root 'bible\43_John.txt'
$all = [System.IO.File]::ReadAllText($book, [System.Text.Encoding]::UTF8)
$lines = $all -split "`n"
$start = [Array]::FindIndex($lines, [Predicate[string]] { param($l) $l.StartsWith('John 3:16 ') })
$p = New-Screen; $g = $p[1]
$maxW = 238; $lineH = 18; $maxLines = [Math]::Floor(($H - 8) / $lineH)
$out_lines = New-Object System.Collections.ArrayList
$lastVerse = 16
for ($li = $start; $li -lt $lines.Count -and $out_lines.Count -lt $maxLines; $li++) {
  $m = [regex]::Match($lines[$li], '^\S.*? \d+:(\d+)\s+(.*)$')
  # the device font has no curly quotes (the upload makes them straight)
  $text = $m.Groups[2].Value.Replace([char]0x2018, [char]39).Replace([char]0x2019, [char]39).Replace([char]0x201C, [char]34).Replace([char]0x201D, [char]34)
  $words = @($m.Groups[1].Value) + ($text -split ' ')
  $cur = ''
  $complete = $true
  foreach ($word in $words) {
    $cand = if ($cur) { "$cur $word" } else { $word }
    if ((TextW $g $readFont $cand) / $S -gt $maxW) {
      [void]$out_lines.Add($cur); $cur = $word
      if ($out_lines.Count -ge $maxLines) { $complete = $false; break }
    } else { $cur = $cand }
  }
  if ($out_lines.Count -lt $maxLines -and $cur) { [void]$out_lines.Add($cur) }
  $lastVerse = [int]$m.Groups[1].Value
  if (-not $complete) { break }
}
$by = [Math]::Round((Ascent $readFont) / $S)
foreach ($l in $out_lines) { Txt $g $readFont $l 6 $by; $by += $lineH }
$label = "John 3:16-$lastVerse"
$lw = (TextW $g $smallFont $label) / $S
Txt $g $smallFont $label ($W - 6 - $lw) ($H - 1)
$bw = 238 - ($lw + 8)
Rect $g 6 ($H - 7) $bw 4 $false
Rect $g 7 ($H - 6) ([int](($bw - 2) * 10431 / 108913)) 2 $true
$shots['verse'] = Save $p 'verse'

# Put each screen into the mockup photo (screen area found by measuring the photo)
$photo = New-Object System.Drawing.Bitmap $Mockup
$area = New-Object System.Drawing.Rectangle 447, 420, 539, 263
foreach ($k in $shots.Keys) {
  $scr = New-Object System.Drawing.Bitmap $shots[$k]
  # e-paper tones: white -> warm grey paper, black -> soft ink
  $tinted = New-Object System.Drawing.Bitmap $scr.Width, $scr.Height
  $gt = [System.Drawing.Graphics]::FromImage($tinted)
  $cm = New-Object System.Drawing.Imaging.ColorMatrix
  $cm.Matrix00 = 0.67; $cm.Matrix11 = 0.67; $cm.Matrix22 = 0.68
  $cm.Matrix40 = 0.17; $cm.Matrix41 = 0.16; $cm.Matrix42 = 0.14
  $ia = New-Object System.Drawing.Imaging.ImageAttributes
  $ia.SetColorMatrix($cm)
  $gt.DrawImage($scr, (New-Object System.Drawing.Rectangle 0, 0, $scr.Width, $scr.Height), 0, 0, $scr.Width, $scr.Height, 'Pixel', $ia)
  $gt.Dispose()
  $dev = New-Object System.Drawing.Bitmap $photo
  $gd = [System.Drawing.Graphics]::FromImage($dev)
  $gd.InterpolationMode = 'HighQualityBicubic'
  # clear the old screen content, then draw the new screen
  $gd.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(214, 213, 208))), 445, 413, 543, 277)
  $gd.DrawImage($tinted, $area)
  $gd.Dispose()
  # Save as a smaller JPG for the web page (1100 px wide, quality 88)
  $webW = 1100; $webH = [int]($dev.Height * $webW / $dev.Width)
  $web = New-Object System.Drawing.Bitmap $webW, $webH
  $gw = [System.Drawing.Graphics]::FromImage($web)
  $gw.InterpolationMode = 'HighQualityBicubic'
  $gw.DrawImage($dev, 0, 0, $webW, $webH)
  $gw.Dispose()
  $jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]88)
  $web.Save((Join-Path $out "device-$k.jpg"), $jpg, $ep)
  $web.Dispose(); $dev.Dispose(); $tinted.Dispose(); $scr.Dispose()
  "made device-$k.jpg"
}
$photo.Dispose()
