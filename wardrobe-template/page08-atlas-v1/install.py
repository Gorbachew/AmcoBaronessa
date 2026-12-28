from pathlib import Path
p=Path(__file__).with_name('fit.py')
s=p.read_text().split('for j in range(3):')[0]
s=s.replace(' im.save(',''' if i<3:
  import numpy as np
  b=np.asarray(base)[:,:,3]
  pixels=np.asarray(im)
  for y in range(299,595):
   edges=np.flatnonzero(b[y]>128)
   ink=np.flatnonzero(pixels[y,:,3]>128)
   if not len(ink) or not len(edges):continue
   start=int(ink[0]); end=int(edges[0])-8
   if start>end and start<265:
    anchor=max(start+24,265)
    im.paste(im.crop((start,y,anchor,y+1)).resize((anchor-end,1),2),(end,y))
 im.save(''')
s+="""
out=grid.copy()
for i,im in enumerate(ims):
 shutil.copy(d/('new-'+ids[i]+'.png'),w/'clothing'/(ids[i]+'.png'))
 out.alpha_composite(im,xy(i))
 for n in ['05-hands','06-locks']:out.alpha_composite(Image.open(w/(n+'.png')),xy(i))
out.resize((846,1006),1).save(d/'sheet.png')
"""
p.write_text(s)
