"""Original procedural glow, leaf and light textures for the WoW renderer."""
import numpy as np
from PIL import Image
from pathlib import Path
out=Path('AbathurClearcast')
def save(name,r,g,b,a):
    rgba=np.stack(np.broadcast_arrays(r,g,b,a),axis=-1)
    Image.fromarray((255*np.clip(rgba,0,1)).astype('uint8')).save(out/(name+'.tga'))
exp,sin,cos,pi=np.exp,np.sin,np.cos,np.pi
y,x=np.mgrid[0:128,0:1024]/np.array([127,1023])[:,None,None]
for j in range(2):
    u=x*2*pi+j*2
    field=.5+.24*sin(u*5+5*y)+.15*sin(u*12-3*y)+.08*cos(31*u+7*y)+.03*sin(88*u)
    fog=exp(-y*(4.4-2*field))*(1-y)**1.4
    ribbons=0
    for i in range(6):
        wave=.12+i*.046+.105*sin(u*(2+i%3)+i*.8)+.065*sin(5*u+i*.5)+.028*cos(11*u+1.6*i)
        d=y-wave
        ribbons+=(.45+.4*sin(3*u+i*1.1))*(.45*exp(-(d/.062)**2)+.8*exp(-(d/.009)**2))
    t=fog*(.68+field)+ribbons*(1-y)**2
    save('Veil'+str(j),.035+.115*t,.94,.24+.22*(1-field),t*(1 if not j else .78))
y,x=np.mgrid[-1:1:128j,-1:1:128j]
r=x*x+y*y
save('Wisp',.95,1,.47+.52*exp(-r*85),.34*exp(-r*6)+1.2*exp(-r*95)+.36*(exp(-x*x*1600-y*y*14)+exp(-y*y*1600-x*x*14)))
for j in range(2):
    p=np.clip((x+.76)/1.63,0,1)
    axis=.15*sin(p*pi*1.36)-.055
    h=y-axis
    width=(.32 if j==0 else .235)*np.maximum(0,sin(p*pi))**.89*(1.17-.45*p)*(1+.024*sin(p*15*pi))
    d=abs(h)-width
    leaf=np.clip(.5-d*52,0,1)*((x>-.76)&(x<.87))
    stem=exp(-(h/.014)**2)*(x<.85)*(x>-.96)
    veins=exp(-(sin(20*(x-abs(h)*1.13))/.18)**2)*leaf
    light=.16+.5*(h<0)+.16*sin(p*4)+.24*veins+.55*exp(-(d/.021)**2)+stem
    halo=.45*exp(-np.maximum(d,0)*9)*exp(-r*1.8)
    save('Leaf'+str(j),.13+.44*light+.26*j,.65+.44*light,.09+.26*light,leaf+stem+halo)
# Innervate: long edge ribbons, moon and stars
y,x=np.mgrid[0:128,0:1024]/np.array([127,1023])[:,None,None]
for j in range(2):
    ribbons=0
    for i in range(6):
        u=x*2*pi*(3+i)+i*4+j*2
        d=y-(.07+.065*i+.055*sin(u)+.045*cos(u*.57))
        ribbons+=exp(-(d/.009)**2)+.32*exp(-(d/.038)**2)
    fog=exp(-5*y)*(1-y)
    save('Tide'+str(j),.04+.23*ribbons,.32+.43*ribbons+.32*fog,1, (1.3*fog+.48*ribbons)*(1-y))
y,x=np.mgrid[-1:1:128j,-1:1:128j]
r=np.hypot(x,y)
moon=np.maximum(r-.53,.49-np.hypot(x-.22,y+.15))
a=np.clip(.5-moon*60,0,1)+.67*exp(-abs(moon)*11)+.35*exp(-4*r*r)
save('Luna',.2+.65*(moon<0),.55+.45*(moon<0),1,a)
a=exp(-9*r*r)+exp(-55*abs(x*y)-3*r*r)
save('Spark',.25+.75*exp(-12*r*r),.65+.35*exp(-12*r*r),1,a)
