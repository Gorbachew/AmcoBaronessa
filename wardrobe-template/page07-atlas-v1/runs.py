from prep import *
import numpy as np
for i in [0,2,3,4,5]:
 a=np.array(Image.open(d/('new-'+ids[i]+'.png')))[:,:,3]
 print(i)
 for y in [295,320,350,375,410,460,500,535,565,590,620,640,660,700,780,840]:
  print(y,np.where(np.diff(a[y]>128))[0])
