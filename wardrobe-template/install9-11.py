from PIL import Image,ImageDraw,ImageFilter
from pathlib import Path
import shutil
src=Path.home()/'.codex/generated_images/01a2bd78-68a0-72f2-82e4-90953866fe6a'
w=Path('../game/wardrobe')
allids=[]
for n,key in enumerate(['4590a165','99173522','016d5145'],9):
 d=Path(f'page{n:02}-atlas-v1')
 ids=[line.split('|')[1] for line in (d/'items.txt').read_text('utf8').splitlines()[1:]]
 allids.extend(ids)
 shutil.copy(next(src.glob('exec-'+key+'*.png')),d/'raw.png')
 a=Image.open(d/'raw.png').convert('RGBA')
 draw=ImageDraw.Draw(a)
 def cut(*pts):draw.polygon(pts,fill=(0,0,0,0))
 if n==9:
  cut((1001,230),(1075,212),(1080,392),(1028,391),(1026,345),(1015,285))
  cut((181,56),(240,56),(243,80),(220,114),(198,91))
  ic=Image.open(d/'icon-backstage-romance.png').convert('RGBA')
  ic=ic.crop(ic.getbbox()).resize((256,260),1)
  mask=Image.new('L',ic.size)
  ImageDraw.Draw(mask).polygon([(49,49),(78,32),(178,32),(210,50),(211,117),(160,187),(99,187),(47,116)],255)
  a.paste(ic,(795,77),mask.filter(ImageFilter.GaussianBlur(4)))
 if n==10:
  cut((50,282),(124,273),(201,260),(185,300),(198,337),(217,306),(235,329),(251,309),(228,259),(311,275),(355,421),(50,430))
  cut((518,84),(589,84),(593,109),(565,185),(540,142),(517,111))
 if n==11:cut((529,934),(595,934),(587,951),(542,950))
 atlas=a.resize((2817,3350),1);atlas.save(d/'atlas2.png')
 grid=Image.open(d/'grid.png').convert('RGBA')
 Image.alpha_composite(grid,atlas).save(d/'preview2.png')
 data={
 9:[(14,50,378,383,36,246,800,850),(382,110,702,348,90,328,766,687),(716,53,1075,384,58,265,851,827),(80,818,325,1116,211,278,718,762),(336,826,751,1441,0,300,939,1662),(773,816,1048,1176,158,270,760,1052)],
 10:[(28,85,369,346,64,267,849,700),(380,75,726,442,56,242,816,819),(744,285,1057,460,163,650,764,993),(0,798,454,1447,0,261,939,1665),(432,939,710,1412,128,590,775,1582),(744,855,1048,1105,67,349,791,853)],
 11:[(64,61,327,344,224,276,700,721),(418,60,679,369,230,272,702,755),(685,61,1081,425,28,241,803,861),(1,926,374,1279,32,237,798,860),(375,926,725,1273,62,254,848,820),(739,930,1075,1234,98,262,827,766)]}[n]
 for i,(l,t,r,b,x,y,u,v) in enumerate(data):
  layer=Image.new('RGBA',(939,1675))
  part=atlas.crop((round(l*2817/a.width),round(t*3350/a.height),round(r*2817/a.width),round(b*3350/a.height))).resize((u-x,v-y),1)
  layer.paste(part,(x,y))
  if n==10 and i==3:ImageDraw.Draw(layer).polygon([(880,500),(938,500),(938,1520),(873,1280)],(0,0,0,0))
  if n==10 and i==4:ImageDraw.Draw(layer).polygon([(128,1250),(179,1582),(128,1582)],(0,0,0,0))
  layer.save(d/('new-'+ids[i]+'.png'))
  layer.save(w/'clothing'/(ids[i]+'.png'))
  pos=(i%3*939,i//3*1675)
  for im in [layer,Image.open(w/'05-hands.png'),Image.open(w/'06-locks.png')]:grid.alpha_composite(im,pos)
 grid.resize((846,1006),1).save(d/'sheet.png')
p=w/'igor.gd'
s=p.read_bytes()
needle=b'"backstage-bikini-bottom", "backstage-bikini-top"]'
assert needle in s
p.write_bytes(s.replace(needle,needle[:-1]+''.join(',\n\t\t'+', '.join('"'+k+'"' for k in allids[i:i+3]) for i in range(0,18,3)).encode()+b']',1))
