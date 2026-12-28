from pathlib import Path
from PIL import Image,ImageDraw
import shutil,re
w=Path('game/wardrobe')
src=Path.home()/'.codex/generated_images/01a2be34-07a0-7c42-9040-3351fd58a500'
keys=[]
for n,key,boxes in [(15,'d010',[(5,80,404,460),(420,96,722,485),(750,90,1060,640),(0,770,452,1440),(371,755,744,1100),(728,930,1085,1210)]),(16,'0780',[(0,120,394,510),(394,165,687,680),(687,120,1085,550),(0,900,420,1380),(470,900,617,1040)])]:
 d=Path(f'wardrobe-template/page{n}-atlas-v1')
 shutil.copy(next(src.glob('exec-'+key+'*.png')),d/'raw.png')
 a=Image.open(d/'raw.png')
 print(a.size,a.mode)
 assert a.mode=='RGBA' and a.width==1085
 atlas=a.resize((2817,3350),1);atlas.save(d/'atlas2.png')
 grid=Image.open(d/'grid.png')
 Image.alpha_composite(grid,atlas).save(d/'preview2.png')
 ids=[l.split('|')[1] for l in (d/'items.txt').read_text('utf8').splitlines()[1:]]
 for i,k in enumerate(ids):
  keys.append(k)
  im=a.copy()
  draw=ImageDraw.Draw(im)
  if n==15 and i==1:
   for y in range(220,450):
    for x in range(650,722):
     r,g,b,t=im.getpixel((x,y))
     if b>108 or b-r>22: im.putpixel((x,y),(0,0,0,0))
  if n==15 and i==3:draw.polygon([(370,770),(460,770),(460,1140),(406,1140),(370,965)],0)
  if n==15 and i==4:
   draw.polygon([(371,950),(403,1100),(371,1100)],0)
   draw.rectangle((742,1040,750,1100),0)
  if n==15 and i==5:draw.rectangle((720,930,741,1090),0)
  im=im.crop(boxes[i]);im=im.crop(im.getchannel('A').point(lambda x:255 if x>90 else 0).getbbox())
  old=Image.open(d/(k+'.png'));x,y,u,v=old.getbbox()
  out=Image.new('RGBA',old.size);out.paste(im.resize((u-x,v-y),1),(x,y));out.save(d/('new-'+k+'.png'))
  for j in [out,Image.open(w/'05-hands.png'),Image.open(w/'06-locks.png')]:grid.alpha_composite(j,(939*(i%3),1675*(i//3)))
 if n==16:grid.paste((0,0,0,0),(1878,1675,2817,3350))
 grid.resize((846,1006),1).save(d/'sheet.png')
 grid.resize((360,428),1).save(d/'check.png')
