"""Generate seamless original surface maps. Python + numpy + Pillow."""
from PIL import Image,ImageDraw
import numpy as np
rng=np.random.default_rng(414)
N=128
y,x=np.mgrid[:N,:N]
def noise(a,b=None):
    return np.asarray(Image.fromarray(rng.normal(size=(b or a,a)).astype('f')).resize((N,N),Image.Resampling.BICUBIC))
fine=noise(128)
def save(name,data):
    Image.fromarray(np.clip(data,0,255).astype('uint8')).save('assets/'+name+'.png')
save('cimento',205+noise(7)*8+noise(24)*8+fine*11-40*(fine<-1.85)-24*((x%64==0)|(y==0))-40*((x%64-6)**2+(y%58-9)**2<3))
save('pista',177+noise(7)*9+noise(44)*14+fine*26+30*(fine>1.6))
save('grama',169+noise(20)*17+noise(58)*19+fine*29)
save('linho',196+fine*12+12*((x+y)%2))
save('madeira',183+noise(12,2)*19+noise(65,5)*15+fine*6+9*np.sin(.9*x+2*noise(9,3))-51*(x%16==0)-50*((y+x//16*47)%128==0))
save('pedra',218+noise(9)*6+noise(64)*4-45*(np.abs(noise(4)+noise(16)*.13)<.049)-50*((x==0)|(y==0)))
brick=183+fine*13+noise(13)*9
for j in range(0,128,16):
    i=0
    while i<128:
        w=int(rng.integers(16,52))
        brick[j:j+15,i:i+w]+=rng.uniform(-36,38)
        brick[j:j+16,i]=70
        i+=w
    brick[j]=68
save('muro',brick)
im=Image.new('RGB',(256,128),'#f0c78a')
d=ImageDraw.Draw(im)
d.ellipse((167,15,208,56),'#ef592d')
for j,c in enumerate(['#d7926d','#a65743','#462948','#1c3942','#112432']):
    d.polygon([(0,128)]+[(i,47+j*15+rng.uniform(-5,4)+np.sin(i/31+j)*16) for i in range(0,265,8)]+[(256,128)],c)
for a in range(40):
    i=int(rng.integers(256));j=int(rng.integers(86,115))
    d.rectangle((i,j,i+2,j+1),'#ffcc81')
im.save('assets/serra.png')
