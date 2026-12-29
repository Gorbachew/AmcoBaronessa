Add-Type -AssemblyName System.Drawing
$d=$PSScriptRoot
$w=(Resolve-Path "$d/../../game/wardrobe").Path
$src=[Drawing.Bitmap]::new("$d/raw.png")
$atlas=[Drawing.Bitmap]::new(2817,3350)
$g=[Drawing.Graphics]::FromImage($atlas)
$rows=@(
@('lolita-heart',0,110,415,570,12,263,873,889),
@('striped-denim',390,118,386,375,62,254,743,577),
@('champagne-shirt',777,120,373,394,62,254,748,580),
@('leopard-tee',0,780,388,390,58,265,771,532),
@('uniform-suit',390,774,413,392,65,231,739,589),
@('uniform-skirt',811,780,334,493,164,558,568,663))
$n=0
foreach($r in $rows){
 $id=$r[0]
 $piece=$src.Clone([Drawing.Rectangle]::new($r[1],$r[2],$r[3],$r[4]),$src.PixelFormat)
 if($n -lt 2){
  $cut=[Drawing.Graphics]::FromImage($piece)
  $cut.CompositingMode='SourceCopy'
  if($n -eq 0){$cut.FillRectangle([Drawing.Brushes]::Transparent,380,0,35,260)}
  else{$cut.FillRectangle([Drawing.Brushes]::Transparent,0,255,36,120)}
  $cut.Dispose()
 }
 $layer=[Drawing.Bitmap]::new(939,1675)
 $p=[Drawing.Graphics]::FromImage($layer)
 $p.InterpolationMode='HighQualityBicubic'
 $p.DrawImage($piece,$r[5],$r[6],$r[7],$r[8])
 $p.Dispose();$piece.Dispose()
 $layer.Save("$d/new-$id.png",[Drawing.Imaging.ImageFormat]::Png)
 $g.DrawImageUnscaled($layer,939*($n%3),[int](1675*[math]::Floor($n/3)))
 $layer.Dispose();$n++
}
$g.Dispose();$src.Dispose()
$atlas.Save("$d/atlas2.png",[Drawing.Imaging.ImageFormat]::Png)
$grid=[Drawing.Bitmap]::new("$d/../page06-atlas-v1/grid.png")
$g=[Drawing.Graphics]::FromImage($grid);$g.DrawImageUnscaled($atlas,0,0);$g.Dispose()
$grid.Save("$d/preview2.png",[Drawing.Imaging.ImageFormat]::Png)
$grid.Dispose();$atlas.Dispose()
