from prep import *
import numpy as np
a=Image.open(d/'raw.png')
print(a.mode,a.getextrema()[-1])
a=a.resize(grid.size,1);a.save(d/'atlas2.png')
Image.alpha_composite(grid,a).save(d/'preview2.png')
for s in [1,.95,.90,.85]:
 out=grid.copy()
 for i in range(6):
  x,y=xy(i)
  p=a.crop((x,y,x+939,y+1675)).resize((round(939*s),round(1675*s)),1)
  out.alpha_composite(p,(x+(939-p.width)//2,y+(1675-p.height)//2))
 out.resize((423,503),1).save(d/f's{s}.png')
for im in [base,Image.open(w/'05-hands.png')]:
 for y in range(260,881,40):
  t=np.where(np.diff(np.array(im.getchannel('A'))[y]>120))[0];print(y,t)
