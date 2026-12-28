from prep import *
r=Image.open(d/'raw.png');print(r.size,r.mode,r.getextrema()[-1])
a=r.resize(grid.size,1);a.save(d/'atlas2.png')
p=Image.alpha_composite(grid,a);p.save(d/'preview2.png');p.resize((480,571)).save(d/'p.png')
for i in range(6):
 x,y=xy(i)
 print(a.crop((x,y,x+939,y+1675)).getchannel(3).point(lambda t:255 if t>110 else 0).getbbox())
for s in [.95,.9,.85]:
 out=grid.copy()
 for i in range(6):
  x,y=xy(i); z=a.crop((x,y,x+939,y+1675)).resize((round(939*s),round(1675*s)))
  out.alpha_composite(z,(x+(939-z.width)//2,y+(1675-z.height)//2))
 out.resize((300,357)).save(d/f't{round(s*100)}.png')
