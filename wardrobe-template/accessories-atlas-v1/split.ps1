param([switch]$EarmuffsOnly)
Add-Type -AssemblyName System.Drawing
$d=$PSScriptRoot
$w=(Resolve-Path "$d/../../game/wardrobe/jewelry").Path
$src=[Drawing.Bitmap]::new("$d/raw.png")
$sheet=[Drawing.Bitmap]::new(2817,5025)
$canvas=[Drawing.Graphics]::FromImage($sheet)
$ids='jewel24','jewel25','jewel26','painted-earmuffs','painted-enamel-clips','stage-clips','backstage-clip','jewel37','jewel38'
function Place-Part($x,$y,$width,$height,$cx,$cy,$a,$b,$angle){
 $part=$src.Clone([Drawing.Rectangle]::new($x,$y,$width,$height),$src.PixelFormat)
 $g.ResetTransform()
 $g.TranslateTransform($cx,$cy)
 $g.RotateTransform($angle)
 $g.DrawImage($part,[Drawing.RectangleF]::new((-$a/2),(-$b/2),$a,$b))
 $part.Dispose()
}
for($n=0;$n -lt 9;$n++){
 $id=$ids[$n]
 $im=[Drawing.Bitmap]::new(939,1675)
 $g=[Drawing.Graphics]::FromImage($im)
 $g.InterpolationMode='HighQualityBicubic'
 $g.PixelOffsetMode='Half'
 switch($(if($EarmuffsOnly -and $n -ne 3){-1}else{$n})){
  3 {
   $fur=[Drawing.Bitmap]::new("$d/earmuffs-v2.png")
   $g.DrawImage($fur,[Drawing.Rectangle]::new(322,3,267,116),0,65,1254,485,[Drawing.GraphicsUnit]::Pixel)
   $g.DrawImage($fur,[Drawing.Rectangle]::new(322,119,267,79),0,550,1254,550,[Drawing.GraphicsUnit]::Pixel)
   $fur.Dispose()
   # The far pad disappears behind the temple and cheek.
   $g.SmoothingMode='AntiAlias'
   $g.CompositingMode='SourceCopy'
   $g.FillEllipse([Drawing.Brushes]::Transparent,442,90,90,120)
  }
  4 {
   Place-Part 183 354 135 266 374 81 18 42 29
   Place-Part 443 350 135 268 535 81 18 42 -29
  }
  5 {
   Place-Part 697 344 155 272 374 82 24 44 31
   Place-Part 697 344 155 272 544 82 24 44 -31
  }
  6 {Place-Part 978 354 130 265 378 79 22 49 23}
  7 {
   Place-Part 140 635 122 236 327 611 9 18 8
   Place-Part 353 635 148 236 312 633 13 19 10
   Place-Part 586 635 126 236 342 643 10 17 24
   Place-Part 803 635 132 236 309 655 11 19 14
   Place-Part 1025 635 128 236 301 674 8 15 16
  }
  8 {
   Place-Part 50 890 145 280 327 611 12 18 8
   Place-Part 250 890 156 280 312 633 9 19 10
   Place-Part 462 890 156 280 342 643 11 17 24
   Place-Part 669 890 160 280 309 655 12 19 14
   Place-Part 882 890 158 280 330 662 10 17 20
   Place-Part 1090 890 155 280 301 674 9 15 16
  }
  default {
   $old=[Drawing.Bitmap]::new("$w/$id.png")
   $g.DrawImageUnscaled($old,0,0)
   $old.Dispose()
  }
 }
 $g.Dispose()
 if($n -eq 3 -or (!$EarmuffsOnly -and $n -gt 3)){
  $im.Save("$w/$id.png",[Drawing.Imaging.ImageFormat]::Png)
 }
 $canvas.DrawImageUnscaled($im,939*($n%3),[int](1675*[math]::Floor($n/3)))
 $im.Dispose()
}
$ids | Set-Content "$d/items.txt"
$canvas.Dispose()
$sheet.Save("$d/atlas.png",[Drawing.Imaging.ImageFormat]::Png)
$sheet.Dispose();$src.Dispose()
