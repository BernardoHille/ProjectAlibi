"""ÁLIBI original synthetic score and Foley. Run with Python 3 + numpy."""
import numpy as np, wave, pathlib
out=pathlib.Path("assets/som")
out.mkdir(exist_ok=True)
rng=np.random.default_rng(9199)
rate=22050
def time(sec):
    return np.arange(int(rate*sec))/rate
def osc(f,t,p=0):
    return np.sin(2*np.pi*t*f+p)
def chirp(freq):
    return np.sin(2*np.pi*np.cumsum(freq)/rate)
def noise(t,low=0,high=10000):
    freqs=np.fft.rfftfreq(len(t),1/rate)
    spectrum=np.fft.rfft(rng.normal(size=len(t)))
    spectrum[(freqs<low)|(freqs>high)]=0
    data=np.fft.irfft(spectrum,n=len(t))
    return data/(np.std(data)+1e-9)
def env(t,a,d):
    return (1-np.exp(-t/a))*np.exp(-t/d)
def place(track,sound,at,amp=1.):
    i=int(at*rate)%len(track)
    n=min(len(track)-i,len(sound))
    track[i:i+n]+=sound[:n]*amp
    if n<len(sound): track[:len(sound)-n]+=sound[n:]*amp
def save(title,x,loop=False):
    x=x-np.mean(x)
    x=.85*x/np.max(abs(x))
    fade=min(int(rate*.009),len(x)//10)
    x[:fade]*=np.linspace(0,1,fade)
    x[-fade:]*=np.linspace(1,0,fade)
    with wave.open(str(out/(title+'.wav')),'wb') as fp:
        fp.setparams((1,2,rate,0,'NONE','NONE'))
        fp.writeframes((x*32767).astype('<i2').tobytes())
t=time(32)
music=np.zeros_like(t)
for i,notes in enumerate([(38,45,53,64),(34,41,48,57),(31,43,50,58),(33,40,49,55)]*2):
    for j,n in enumerate(notes):
        u=time(7.85)
        f=440*2**((n-69)/12)
        pad=chirp(f+.17*osc(.42,u)+.13*osc(.19,u))+osc(f*2.003,u)*.24+osc(3*f,u)*.08
        place(music,pad*np.sin(np.pi*u/7.85)**2,i*4+.09*j,1/(j+1))
for at,n in [(1,69),(2.5,65),(3,64),(6,60),(9,62),(12,61),(13.5,57),(16.5,69),(17.5,76),(19,77),(21.5,72),(22,69),(25,67),(27,65),(28.5,64),(30,61)]:
    u=time(4)
    f=440*2**((n-69)/12)
    sound=(osc(f,u)+osc(f*2.001,u)*.44+osc(f*3.02,u)*.24+osc(f*4.007,u)*.1)*env(u,.008,.69)
    for k in range(5): place(music,sound,at+.386*k,.46*.49**k)
save('vidro',music)
t=time(8)
beat=np.zeros_like(t)
for i in range(16):
    u=time(.77)
    place(beat,chirp(54+75*np.exp(-u*30))*env(u,.004,.15),.5*i,.7 if i%2 else 1)
    place(beat,noise(u,700,4200)*env(u,.004,.055),.5*i+.26,.083)
save("pulso",beat)
t=time(16)
wind=noise(t,84,340)*(.8+.22*osc(.125,t)+.24*osc(.1875,t))+.23*noise(t,450,1750)*(.55+.35*osc(.0625,t))
save('vento',wind)
birds=np.zeros_like(t)
for start in [1,6.3,12.1]:
    for i in range(5):
        u=time(.238)
        place(birds,chirp(1780+740*osc(3.5,u,.2*i)+160*i)*np.sin(u*np.pi/.238)**3,start+.277*i,.55)
for j in range(6):
    for i in range(7):
        u=time(.075)
        place(birds,osc(4300+j*38,u)*np.sin(np.pi*u/.075)**2,2.6*j+i*.126,.089)
save('mata',birds)
t=time(8)
water=noise(t,280,3700)*.11
for i in range(410):
    u=time(.08)
    place(water,chirp(rng.uniform(430,2400)*(1+u*4))*env(u,.003,.016),rng.random()*8,rng.random()*.36)
save("agua",water)
kitchen=noise(t,1700,7900)*.016
for i in range(17):
    u=time(.7)
    f=rng.uniform(795,1590)
    place(kitchen,(osc(f,u)+osc(f*1.71,u)*.4+osc(f*2.67,u)*.14)*env(u,.001,.086),rng.uniform(1,6),rng.uniform(.04,.58))
save("louca",kitchen)
t=time(.38)
for name,hz,amount in [('piso',189,.32),('rua',102,.67),('madeira',137,.23)]:
    for i in [1,2,3]:
        f=hz*rng.uniform(.86,1.14)
        x=(chirp(f+84*np.exp(-t*28))+noise(t,84,650)*.62)*env(t,.003,.046)
        x+=noise(t,400,4300)*env(t,.014,.051)*amount
        place(x,x.copy()*.31,.089)
        save(name+str(i),x)
t=time(.76)
save("porta",noise(t,75,280)*np.sin(t*np.pi/.76)**2+.14*noise(t,1700,4200)*env(t,.01,.36)+osc(128,t)*env(t,.002,.08))
save("nota",(osc(622.25,t)+osc(932.32,t)*.38)*env(t,.008,.143))
save("impacto",(chirp(46+168*np.exp(-25*t))+noise(t,120,1170)*.59)*env(t,.002,.084))
save("papel",noise(t,620,4260)*env(t,.032,.097)*(.62+.4*osc(18,t)))

# Rádio da lavanderia. Faixas e efeitos autorais, sem qualquer gravação de voz.
t=time(1.36)
save("chamada",(.7*osc(420,t)+.55*osc(444,t))*((t>.17)&(t<.86))+.06*noise(t,200,2500)+.33*noise(t,350,2400)*env(t,.001,.025))
t=time(2)
save("sintonia",noise(t,800,4200)*(.1+.035*osc(.5,t))+.017*chirp(456+108*osc(1,t)))
t=time(6)
crowd=(noise(t,240,1800)+.216*noise(t,1700,4300))*(.22+.31*np.sin(np.pi*t/6)**6)
for i in range(4):
    u=time(.41)
    place(crowd,chirp(1920+31*osc(18,u))*np.sin(np.pi*u/.41)**2,.7+1.431*i,.24)
for i in range(10):
    u=time(.54)
    place(crowd,chirp(86+54*np.exp(-32*u))*env(u,.001,.156),.5+.519*i,1.44)
save('arquibancada',crowd)
t=time(8)
radio=.025*noise(t,250,4100)
for row,chord in enumerate([(52,59,62,66,71),(57,61,64,66,69),(50,57,61,66,69),(47,54,57,63,67)]):
    for j,k in enumerate(chord):
        for at in ([.01,1.05] if j==0 else [.218,.677,1.49]):
            f=440*2**((k-69)/12)
            u=time(1.3)
            pluck=(osc(f,u)+osc(2.004*f,u)*.43+osc(3.009*f,u)*.21)*env(u,.006,.312 if j else .435)
            place(radio,pluck,row*2+at+.012*j,.35 if j else .84)
for i in range(32):
    u=time(.29)
    place(radio,noise(u,1200,4100)*env(u,.006,.052),i*.25,.127 if i%2 else .071)
save('serenata',np.tanh(radio*1.36))
t=time(5)
news=noise(t,180,3670)*.074
for i,key in enumerate([62,66,69,73,71,69,66,74]):
    u=time(.79)
    f=440*2**((key-69)/12)
    place(news,(osc(f,u)+.45*osc(f*2,u))*env(u,.024,.166),.25*i,.59)
save('plantao',news)
