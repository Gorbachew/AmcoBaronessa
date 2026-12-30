node draw.cjs
Add-Type -AssemblyName System.Drawing
$b=[Drawing.Bitmap]::new("$pwd/work/ref-01-base.png")
$m=[Drawing.Bitmap]::new(560,360)
$g=[Drawing.Graphics]::FromImage($m)
foreach($i in 16..19){
$x=(($i-16)%2)*280;$y=[Math]::Floor(($i-16)/2)*180
$g.SetClip([Drawing.Rectangle]::new($x,$y,280,180))
$g.DrawImageUnscaled($b,($x-40),($y-184))
$l=[Drawing.Bitmap]::new("$pwd/jewel$i.png")
$g.DrawImageUnscaled($l,($x-320),($y-184))
$l.Dispose()
}
$m.Save("$pwd/preview.png")

