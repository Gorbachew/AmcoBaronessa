from prep import *
import numpy as np
a=np.array(Image.open(d/'raw.png'))[:,:,3]
for y in [120,140,160,185,210,230,250,265,280,300,315,330,350,380,410,870,935,980,1030,1060,1118,1130]:
 print(y,np.where(np.diff(a[y]>120))[0])
