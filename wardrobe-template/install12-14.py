from pathlib import Path
from PIL import Image,ImageDraw
import shutil
src=Path.home()/'.codex/generated_images/01a2bd78-68a0-72f2-82e4-90953866fe6a'
w=Path('../game/wardrobe')
allids=[]
for n,key in enumerate(['a63c9a1c','352d28a0','15f3e2b8'],12):
 d=Path(f'page{n}-atlas-v1')
 ids=[line.split('|')[1] for line in (d/'items.txt').read_text('utf8').splitlines()[1:]]
 allids.extend(ids)
 shutil.copy(next(src.glob('exec-'+key+'*.png')),d/'raw.png')
 a=Image.open(d/'raw.png').convert('RGBA')
 draw=ImageDraw.Draw(a)
 def cut(*pts):draw.polygon(pts,fill=(0,0,0,0))
 if n==12:
  cut((870,108),(951,108),(946,123),(931,132),(904,134),(883,127))
  cut((177,109),(248,109),(240,123),(216,128),(194,125))
 if n==13:
  cut((169,55),(214,55),(216,89),(210,106),(188,90))
  cut((879,52),(973,52),(966,95),(886,96))
  cut((556,862),(586,876),(595,906),(561,912))
 if n==14:
  cut((886,68),(921,68),(933,111),(932,175),(909,137),(888,97))
  cut((877,990),(933,990),(941,1021),(934,1086),(913,1059),(880,1019))
  cut((529,990),(584,990),(581,1001),(558,1007),(538,1004))
 atlas=a.resize((2817,3350),1);atlas.save(d/'atlas2.png')
 grid=Image.open(d/'grid.png').convert('RGBA')
 Image.alpha_composite(grid,atlas).save(d/'preview2.png')
 data={
 12:[(4,106,389,490,40,246,797,852),(393,304,725,518,145,615,779,1020),(710,103,1084,377,52,257,863,742),(0,933,397,1287,33,278,796,853),(376,1095,742,1312,92,592,832,1023),(792,918,1040,1212,245,278,688,716)],
 13:[(4,54,356,381,36,246,804,850),(366,54,717,390,36,244,799,853),(730,54,1084,390,36,236,804,855),(4,812,359,1216,27,237,807,977),(363,811,725,1158,34,245,811,854),(726,817,1085,1433,20,255,867,1420)],
 14:[(11,76,369,497,28,234,811,1018),(370,80,728,477,22,233,817,979),(730,66,1080,558,18,221,848,1131),(10,998,380,1319,28,242,816,859),(367,984,722,1317,32,231,801,855),(726,987,1083,1325,30,242,807,867)]}[n]
 for i,(l,t,r,b,x,y,u,v) in enumerate(data):
  layer=Image.new('RGBA',(939,1675))
  part=atlas.crop((round(l*2817/a.width),round(t*3350/a.height),round(r*2817/a.width),round(b*3350/a.height))).resize((u-x,v-y),1)
  layer.paste(part,(x,y))
  if n==12 and i==3:ImageDraw.Draw(layer).polygon([(795,711),(748,818),(751,852),(796,852)],(0,0,0,0))
  if n==12 and i==4:ImageDraw.Draw(layer).polygon([(92,592),(148,592),(106,880),(92,913)],(0,0,0,0))
  layer.save(d/('new-'+ids[i]+'.png'))
  pos=(i%3*939,i//3*1675)
  for im in [layer,Image.open(w/'05-hands.png'),Image.open(w/'06-locks.png')]:grid.alpha_composite(im,pos)
 grid.resize((846,1006),1).save(d/'sheet.png')
p=w/'igor.gd'
s=p.read_bytes()
needle=b'"milan-baseball-jersey", "milan-charcoal-tee"]'
assert needle in s and len(set(allids))==18
for i,k in enumerate(allids):
 d=Path(f'page{12+i//6}-atlas-v1')
 shutil.copy(d/('new-'+k+'.png'),w/'clothing'/(k+'.png'))
p.write_bytes(s.replace(needle,needle[:-1]+''.join(',\n\t\t'+', '.join('"'+k+'"' for k in allids[i:i+3]) for i in range(0,18,3)).encode()+b']',1))
