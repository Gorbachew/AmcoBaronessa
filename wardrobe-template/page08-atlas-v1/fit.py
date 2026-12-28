from prep import *
from PIL import ImageDraw
a=Image.open(d/'atlas2.png')
def fit(i,X,rows,cuts=[]):
 mesh=[]
 for (y,v,L),(z,u,R) in zip(rows,rows[1:]):
  for j in range(len(X)-1):
   l,r=X[j:j+2]
   mesh.append(((l,y,r,z),tuple(t*f for t,f in zip([L[j],v,R[j],u,R[j+1],u,L[j+1],v],[2817/1085,3350/1450]*4))))
 src=a.copy()
 if i in (1,2):
  draw=ImageDraw.Draw(src)
  draw.polygon([(0,0),(905 if i==1 else 1830,0),(905 if i==1 else 1830,700),(990 if i==1 else 1910,1050),(0,1050)],(0,0,0,0))
 if i==1:ImageDraw.Draw(src).polygon([(1820,0),(1820,700),(1910,1050),(2200,1050),(2200,0)],(0,0,0,0))
 im=src.transform(base.size,Image.Transform.MESH,mesh,2)
 draw=ImageDraw.Draw(im)
 for poly in cuts:draw.polygon(poly,(0,0,0,0))
 if i<3:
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
 im.save(d/('new-'+ids[i]+'.png'))
 return im
def simple(i,X,S,Y,cuts=[]):return fit(i,X,[(y,v,S) for y,v in Y],cuts)
ims=[]
for i,(l,c,r) in enumerate([(7,216,368),(359,577,722),(719,934,1040)]):
 X=[25,210,270,496,646,703,819]
 lines=[
 [(225,85,[0,76,108,197,288,315,350]),(292,128,[0,76,108,200,288,315,350]),(415,202,[0,65,100,215,295,318,350]),(490,250,[0,73,110,216,294,318,350]),(563,290,[0,89,128,216,289,307,354]),(627,326,[0,83,115,216,293,315,360]),(690,360,[0,86,117,216,297,321,369]),(865,448,[0,86,117,216,310,337,380])],
 [(215,89,[350,419,447,551,650,686,733]),(294,121,[350,419,447,554,650,686,733]),(415,195,[350,413,449,570,635,668,708]),(490,250,[350,419,470,577,632,655,704]),(563,290,[350,445,485,577,637,658,701]),(627,326,[350,442,470,577,643,663,710]),(690,360,[350,442,470,577,655,673,716]),(872,442,[350,442,470,577,667,687,730])],
 [(263,100,[710,799,830,923,1006,1035,1070]),(310,130,[710,799,830,923,1006,1035,1070]),(415,196,[710,766,817,932,1010,1040,1070]),(490,250,[710,782,832,932,1002,1035,1070]),(563,290,[710,800,849,932,1006,1040,1070]),(627,326,[710,803,840,932,1008,1040,1070]),(690,360,[710,803,845,932,1017,1040,1070]),(775,418,[710,803,845,932,1017,1040,1070])]
 ][i]
 ims.append(fit(i,X,lines))
ims.append(simple(3,[244,334,488,600,690],[83,130,202,271,325],[(245,876),(309,906),(450,995),(585,1090),(753,1190)]))
ims.append(simple(4,[100,219,465,704,822],[388,440,548,656,709],[(656,1090),(705,1120),(751,1138),(923,1235),(952,1255)]))
ims.append(simple(5,[245,322,494,611,686],[783,831,910,979,1043],[(245,863),(391,965),(538,1085)]))

out=grid.copy()
for i,im in enumerate(ims):
 shutil.copy(d/('new-'+ids[i]+'.png'),w/'clothing'/(ids[i]+'.png'))
 out.alpha_composite(im,xy(i))
 for n in ['05-hands','06-locks']:out.alpha_composite(Image.open(w/(n+'.png')),xy(i))
out.resize((846,1006),1).save(d/'sheet.png')
