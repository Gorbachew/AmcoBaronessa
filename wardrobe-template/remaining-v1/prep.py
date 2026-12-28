from pathlib import Path
from PIL import Image
import re,shutil
d=Path(__file__).parent
w=Path('game/wardrobe')
s=(w/'catalog.gd').read_text('utf8')
items=re.findall(r'"([^"]+)": "([^"]+)"',s.split('const LOOK_PREVIEWS := {')[1].split('}')[0])
out=Image.new('RGBA',(900,900))
for i,(k,t) in enumerate(items):
 a=Image.open(w/'icons'/(k+'.png')).convert('RGBA');a=a.crop(a.getbbox());a.thumbnail((146,146));out.alpha_composite(a,(i%6*150,i//6*150))
out.save(d/'cards.png')
boxes=[(8,245,919,1570),(0,238,924,1300),(228,590,714,1540),(182,590,762,1560),(0,242,922,1460),(0,250,939,1600),
(10,236,839,856),(73,590,851,988),(138,592,789,995),(72,249,752,695),(281,342,675,544),(76,249,824,987),
(22,236,819,859),(0,354,939,1600),(29,263,806,849),(14,236,811,850),(112,244,747,739),(34,243,803,745),
(240,239,704,706),(40,238,793,845),(13,218,824,855),(18,234,818,858),(24,244,812,852),(90,234,747,829),
(13,218,824,855),(37,252,798,850),(92,234,748,770),(33,237,798,849),(181,600,745,1067),(45,584,884,978),
(123,350,806,994),(8,247,922,1548),(16,245,812,850),(16,231,821,855),(10,222,826,861)]
slots='DDBBDD OBBTTD ODTTTT TTTTTT TTTTBB DDTOO'.replace(' ','')
if __name__=='__main__':
 old=d.parent/'page15-atlas-v1'
 shutil.copy(old/'guide.png',d/'guide.png')
 for n in range(6):
  r=Image.open(old/'refs.png').convert('RGBA');r.paste(0,(300,500,1200,1000));sheet=Image.new('RGBA',(2817,3350))
  rows=[]
  for j,(k,t) in enumerate(items[n*6:n*6+6]):
   i=n*6+j;x,y,u,v=boxes[i];a=w/'icons'/(k+'.png');im=Image.open(a).convert('RGBA');im=im.crop(im.getbbox())
   sheet.alpha_composite(im.resize((u-x,v-y),1),(939*(j%3)+x,1675*(j//3)+y))
   im.thumbnail((288,242));r.alpha_composite(im,(300+j%3*300+(300-im.width)//2,500+j//3*250+(250-im.height)//2))
   rows.append(f'{(95+i)//6+1}.{(95+i)%6+1}|{k}|{t}|{slots[i]}|{a}|{w/"clothing"/a.name}|preview -> direct|{boxes[i]}')
  (d/f'{n}.txt').write_text('\n'.join(rows),'utf8')
  sheet.save(d/f'{n}original.png');sheet=sheet.resize((845,1005),1)
  for im,f in [(sheet,'small'),(r,'refs')]:
   im.save(d/f'{n}{f}.png');im.thumbnail((214,217));im.save(d/f'{n}{f}check.png')
