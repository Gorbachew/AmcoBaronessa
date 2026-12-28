from prep import *
pic=Image.open(d/'final-fit.png')
z=Image.new('RGB',(1260,930))
for i,rects in enumerate([[(123,551,393,721),(646,752,806,972)],[(635,625,797,1015),(242,604,634,784)],[(264,288,680,662)],[(276,278,658,422)],[(123,551,393,721),(646,752,806,972),(308,246,646,450)],[(273,278,673,425)]]):
 x,y=xy(i)
 for j,(l,t,r,b) in enumerate(rects):
  p=pic.crop((x+l,y+t,x+r,y+b))
  z.paste(p,[[(0,0),(270,0)],[(430,0),(592,0)],[(0,222)],[(0,608)],[(592,190),(863,190),(592,422)],[(425,650)]][i][j])
z.save(d/'joints.png')
for j in range(3):
 im=Image.open(d/f'stage{j}.png')
 for i,k in enumerate(ids):
  x,y=xy(i)
  im.crop((x,y,x+939,y+1675)).save(d/f'{k}-stage{j}.png')
