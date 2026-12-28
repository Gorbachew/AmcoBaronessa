from PIL import Image,ImageChops
from pathlib import Path
import shutil,re
d=Path(__file__).parent
w=Path('game/wardrobe')
old=d.parent/'page06-atlas-v1'
ids='beige-knot denim-pleats sand-bows denim-cami cross-sleeves pink-cami'.split()
base=Image.open(w/'01-base.png').convert('RGBA')
grid=Image.open(old/'grid.png').convert('RGBA')
xy=lambda i:(939*(i%3),1675*(i//3))
if __name__=='__main__':
 assert all(ImageChops.difference(grid.crop((x,y,x+939,y+1675)),base).getbbox() is None for x,y in map(xy,range(6)))
 for n in ['guide.png','grid.png']:shutil.copy(old/n,d/n)
 refs=Image.open(old/'refs.png').convert('RGBA')
 refs.paste((0,0,0,0),(300,500,1200,1000))
 sheet=Image.new('RGBA',grid.size)
 cat=(w/'catalog.gd').read_text('utf8')
 rows=['№|ID|Название|Слот|Дизайн|Слой|Вывод до замены (настроек fits нет)']
 for i,k in enumerate(ids):
  a=w/'clothing'/(k+'.png'); b=w/'icons'/a.name
  shutil.copy(a,d/a.name);shutil.copy(b,d/('icon-'+a.name))
  im=Image.open(a); print(k,im.size,im.getbbox());sheet.paste(im,xy(i))
  ic=Image.open(b).convert('RGBA');ic=ic.crop(ic.getbbox());ic.thumbnail((290,244))
  refs.alpha_composite(ic,(300+i%3*300+(300-ic.width)//2,500+i//3*250+(250-ic.height)//2))
  rows.append('|'.join(map(str,[i+1,k,re.search('"'+k+'": "([^"]+)',cat)[1],'bottom' if i==1 else 'top',b,a,'GarmentFit' if i in (3,5) else 'PNG'])))
 (d/'items.txt').write_text('\n'.join(rows),'utf8')
 refs.save(d/'refs.png');sheet.save(d/'original.png');sheet.resize((845,1005),1).save(d/'small.png')
 Image.alpha_composite(grid,sheet).save(d/'before.png')
 s=(old/'final.gd').read_text()
 s=re.sub('for id in .*:',f'for id in {ids}:',s).replace('["top","shorts",id] if index==1 else [id]','["top" if index==1 else "shorts",id]')
 (d/'final.gd').write_text(s)
 (d/'before.gd').write_text(s.replace('final-','before-'))
