$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
Add-Type -AssemblyName System.Drawing
$base=[Drawing.Bitmap]::new((Resolve-Path '../../fixed-head/sleek/final/igor.png').Path)
$sheet=[Drawing.Bitmap]::new(1410,1006)
$g=[Drawing.Graphics]::FromImage($sheet)
$g.Clear([Drawing.Color]::FromArgb(45,40,52))
$g.FillRectangle([Drawing.Brushes]::White,0,503,1410,503)
$g.InterpolationMode='HighQualityBicubic'
$all=$base.Clone()
$paint=[Drawing.Graphics]::FromImage($all)
$names='slippers','shorts','top','hair'
foreach($n in $names){
 $l=[Drawing.Bitmap]::new("$PSScriptRoot/$n.png")
 if($l.Width -ne 939 -or $l.Height -ne 1675 -or ![Drawing.Image]::IsAlphaPixelFormat($l.PixelFormat)){throw $n}
 $paint.DrawImageUnscaled($l,0,0)
 $one=$base.Clone()
 $p=[Drawing.Graphics]::FromImage($one)
 $p.DrawImageUnscaled($l,0,0)
 $p.Dispose()
 foreach($y in 0,503){$g.DrawImage($one,282*$names.IndexOf($n),$y,282,503)}
 $one.Dispose()
 $l.Dispose()
}
$paint.Dispose()
foreach($y in 0,503){$g.DrawImage($all,1128,$y,282,503)}
$g.Dispose()
$sheet.Save("$PSScriptRoot/check.png")
$sheet.Dispose()
$ref=[Drawing.Bitmap]::new("$PSScriptRoot/igor.png")
$original=[Drawing.Bitmap]::new((Resolve-Path '../../../igor-serious.png').Path)
$gaps=0
foreach($y in 106..275){foreach($x in 360..548){if($original.GetPixel($x,$y).A -gt 220 -and $all.GetPixel($x,$y).A -lt 200){$gaps++}}}
"Low alpha inside hair: $gaps"
foreach($b in $all,$ref){
 $bits=$b.LockBits([Drawing.Rectangle]::new(0,0,939,1675),'ReadOnly','Format32bppArgb')
 $data=New-Object byte[] (939*1675*4)
 [Runtime.InteropServices.Marshal]::Copy($bits.Scan0,$data,0,$data.Length)
 $b.UnlockBits($bits)
 $hash=[Convert]::ToBase64String([Security.Cryptography.SHA256]::Create().ComputeHash($data))
 if($b -eq $all){$expected=$hash}elseif($hash -ne $expected){throw 'Composite mismatch'}
}
'Composite matches saved PNG'
$original.Dispose();$all.Dispose();$ref.Dispose();$base.Dispose()
if($gaps){throw 'Review hair edge'}
} finally {Pop-Location}
