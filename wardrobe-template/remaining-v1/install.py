from prep import *
assert len(slots)==len(items)==35
p=w/'igor.gd';g=p.read_text('utf8')
start=s.index('\t0: {',s.index('const LOOK_PREVIEWS'))
end=s.index('\t1: {',start)
s=s[:start]+s[end:]
def append(s,key,lines):
 pos=s.index('\n}',s.index('const '+key+' := {'))
 return s[:pos]+'\n'+'\n'.join(lines)+s[pos:]
s=append(s,'CLOTHING',[f'\t"{k}": "{t}",' for k,t in items])
mapping=dict(D='"top", "bottom"',T='"top"',B='"bottom"',O='"outerwear"')
s=append(s,'FITTED_SLOTS',[f'\t"{k}": [{mapping[slots[i]]}],' for i,(k,t) in enumerate(items)])
needle='"stage-raspberry", "stage-bib"]'
assert needle in g
g=g.replace(needle,needle[:-1]+''.join(',\n\t\t'+', '.join('"'+k+'"' for k,t in items[i:i+3]) for i in range(0,35,3))+']')
for k,t in items:
 a=d/(k+'.png');im=Image.open(a)
 assert im.size==(939,1675) and im.mode=='RGBA' and im.getbbox() and not (w/'clothing'/a.name).exists()
for k,t in items:shutil.copy(d/(k+'.png'),w/'clothing')
for path,data in [(p,g),(w/'catalog.gd',s)]:
 path.write_bytes(data.replace('\n','\r\n' if b'\r\n' in path.read_bytes() else '\n').encode())
