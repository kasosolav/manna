# Makes manna_sleep_icon.h (250 x 122, 1 bit) from the Manna logo photo.
# Usage: powershell -File make_sleep_icon.ps1 <photo> <output .h>
# Finds the dark writing inside the white screen area of the photo, scales it to fit,
# and centers it. Bit 1 = white background, bit 0 = black writing (the format the firmware expects).
param(
  [string]$Photo,
  [string]$Out,
  [int[]]$Area = @(450, 405, 1000, 685),   # white screen area in the photo: x1, y1, x2, y2
  [int]$Dark = 110,                        # pixels darker than this are writing
  [int]$MaxW = 220, [int]$MaxH = 96        # biggest size of the word on the 250 x 122 screen
)
Add-Type -AssemblyName System.Drawing
$W = 250; $H = 122

$src = New-Object System.Drawing.Bitmap $Photo
function Lum($c) { 0.299 * $c.R + 0.587 * $c.G + 0.114 * $c.B }

# 1. Bounding box of the writing
$x1 = 99999; $y1 = 99999; $x2 = -1; $y2 = -1
for ($y = $Area[1]; $y -lt $Area[3]; $y++) {
  for ($x = $Area[0]; $x -lt $Area[2]; $x++) {
    if ((Lum $src.GetPixel($x, $y)) -lt $Dark) {
      if ($x -lt $x1) { $x1 = $x }; if ($x -gt $x2) { $x2 = $x }
      if ($y -lt $y1) { $y1 = $y }; if ($y -gt $y2) { $y2 = $y }
    }
  }
}
if ($x2 -lt 0) { throw "No writing found" }
$bw = $x2 - $x1 + 1; $bh = $y2 - $y1 + 1
$scale = [Math]::Min($MaxW / $bw, $MaxH / $bh)
$dw = [int]($bw * $scale); $dh = [int]($bh * $scale)
$dx = [int](($W - $dw) / 2); $dy = [int](($H - $dh) / 2)

# 2. Draw the cropped word, scaled, centered on a white 250 x 122 canvas
$dst = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($dst)
$g.Clear([System.Drawing.Color]::White)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($src, (New-Object System.Drawing.Rectangle $dx, $dy, $dw, $dh),
             (New-Object System.Drawing.Rectangle $x1, $y1, $bw, $bh), [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose(); $src.Dispose()

# 3. 1-bit XBM bytes (LSB first, 32 bytes per row)
$bpr = [int][Math]::Ceiling($W / 8)
$bytes = New-Object byte[] ($bpr * $H)
for ($y = 0; $y -lt $H; $y++) {
  for ($x = 0; $x -lt $W; $x++) {
    $white = (Lum $dst.GetPixel($x, $y)) -ge 140
    if ($white) { $bytes[$y * $bpr + [int][Math]::Floor($x / 8)] = $bytes[$y * $bpr + [int][Math]::Floor($x / 8)] -bor (1 -shl ($x % 8)) }
  }
  # padding bits past x=249 stay 0 (last byte 0x03)
}
$dst.Dispose()

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("#ifndef MANNA_SLEEP_ICON_H")
[void]$sb.AppendLine("#define MANNA_SLEEP_ICON_H")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("// Handwritten 'Manna' logo, made by bible-tools/make_sleep_icon.ps1")
[void]$sb.AppendLine("#define manna_sleep_icon_width $W")
[void]$sb.AppendLine("#define manna_sleep_icon_height $H")
[void]$sb.AppendLine("static const unsigned char manna_sleep_icon_bits[] PROGMEM = {")
for ($i = 0; $i -lt $bytes.Length; $i += 16) {
  $row = ($bytes[$i..([Math]::Min($i + 15, $bytes.Length - 1))] | ForEach-Object { "0x{0:x2}" -f $_ }) -join ", "
  [void]$sb.AppendLine($row + ",")
}
[void]$sb.AppendLine("};")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("#endif")
[System.IO.File]::WriteAllText($Out, $sb.ToString())
"Word box in photo: $x1,$y1 to $x2,$y2  ->  ${dw}x${dh} at $dx,$dy. Bytes: $($bytes.Length)"
