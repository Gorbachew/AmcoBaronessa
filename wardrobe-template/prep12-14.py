from pathlib import Path
import re,shutil
root=Path('wardrobe-template')
src=root/'page08-atlas-v1'
cat=Path('game/wardrobe/catalog.gd').read_text('utf8')
keys=re.findall(r'^\s*"([^"]+)": "',cat.split('const CLOTHING := {')[1].split('}')[0],re.M)
for n in range(12,15):
 ids=keys[6*n-9:6*n-3]
 print(n,ids)
 d=root/f'page{n:02}-atlas-v1'
 d.mkdir()
 s=(src/'prep.py').read_text('utf-8-sig').split(' s=(old/')[0]
 s=re.sub("ids='.*?'.split",f"ids='{' '.join(ids)}'.split",s).replace("'bottom' if i==4 else 'top'",'''re.search('"'+k+'": (\\[.*?\\])',cat)[1]''').replace("i in (0,1,3)","k in (w/'garment_fit.gd').read_text('utf8')")
 (d/'prep.py').write_text(s,'utf8')
 exec(compile(s,str(d/'prep.py'),'exec'),dict(__file__=str(d/'prep.py'),__name__='__main__'))

