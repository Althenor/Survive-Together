"""The knight's sword of the Iron Broadsword. Older than pen.py, so it brings its own pen."""
from PIL import Image, ImageDraw
import math, random


def draw():
    SS=6; W,H=140,344; INK=(12,10,10,255); random.seed(23)
    im=Image.new("RGBA",(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(im)
    bend=lambda y: 70+3.2*math.sin((y-20)/330*math.pi*1.15)-1.5      # the whole sword leans and bows a little
    def at(p): return [(bend(y)+x,y) for x,y in p]
    def P(p): return [(x*SS,y*SS) for x,y in p]
    def fill(p,c): d.polygon(P(at(p)),fill=c)
    def stroke(p,w0,w1=None,c=INK,jit=.5):
        """A pen line: swells in the middle, wobbles, ends thin."""
        p=at(p); w1=w0 if w1 is None else w1
        seg=[math.hypot(b[0]-a[0],b[1]-a[1]) for a,b in zip(p,p[1:])]; tot=sum(seg) or 1; done=0; wob=random.random()*6
        for (a,b),l in zip(zip(p,p[1:]),seg):
            n=max(2,int(l*2))
            for i in range(n+1):
                t=(done+l*i/n)/tot; r=(w0+(w1-w0)*t)*(.62+.38*math.sin(math.pi*min(1,max(0,t))))/2+.25
                x=a[0]+(b[0]-a[0])*i/n+jit*math.sin(t*9+wob); y=a[1]+(b[1]-a[1])*i/n+jit*math.cos(t*7+wob)
                d.ellipse([(x-r)*SS,(y-r)*SS,(x+r)*SS,(y+r)*SS],fill=c)
            done+=l
    def outline(p,w=7.5):
        w*=.78
        n=len(p)
        for i in range(n): 
            a,b=p[i],p[(i+1)%n]; stroke([a,b],w*random.uniform(.85,1.15),jit=.45)
            x,y=at([a])[0]; r=w*.3; d.ellipse([(x-r)*SS,(y-r)*SS,(x+r)*SS,(y+r)*SS],fill=INK)
    LIGHT,MID,DARK,WHITE=(205,206,203,255),(160,161,161,255),(112,112,115,255),(243,243,238,255)
    # blade
    blade=[(1,9),(9,27),(17,50),(18,104),(21,150),(20,200),(22,251),(-21,251),(-20,205),(-18,150),(-19,98),(-15,50),(-8,26)]
    fill(blade,LIGHT); fill([(1,9),(9,27),(17,50),(18,104),(21,150),(20,200),(22,251),(2,251),(1,120)],MID)
    fill([(13,60),(18,104),(21,150),(20,200),(22,251),(13,251),(14,160)],DARK)
    fill([(-5,92),(1,80),(6,93),(7,251),(-6,251)],DARK); fill([(-5,92),(-1,86),(0,251),(-6,251)],(136,136,138,255))
    fill([(-14,58),(-10,52),(-11,120),(-14,128)],WHITE); fill([(-15,150),(-11,143),(-11,186),(-15,196)],WHITE); fill([(-3,24),(0,18),(0,44),(-3,50)],WHITE)
    outline(blade)
    stroke([(-5,250),(-5,170),(-4,95),(1,81)],3.4,1.2); stroke([(7,250),(7,176),(6,97),(1,81)],3.0,1.0)
    for y in (62,68,75,112,119,127,171,178,186,193,226,233): stroke([(19.5,y),(11+random.uniform(-2,2),y+7)],2.2,.6)
    for y in (104,111,205,212,240): stroke([(-18,y),(-12+random.uniform(-1,2),y+4)],1.9,.5)
    for y,x in ((136,0),(158,-1),(214,1)): stroke([(x-3,y+7),(x+4,y)],1.6,.5)
    # chips in the edge
    for x,y,s in ((18.5,86,1),(-19.5,137,-1),(21.5,216,1)):
        d.polygon(P(at([(x+2.5*s,y-4),(x-4.5*s,y),(x+2.5*s,y+5)])),fill=INK)
    # grip
    grip=[(-8,262),(9,261),(10,287),(8,316),(-8,316),(-10,286)]
    fill(grip,(122,72,44,255)); fill([(3,262),(9,261),(10,287),(8,316),(2,316)],(84,46,30,255)); outline(grip,6.5)
    for y in (270,279,288,297,306): stroke([(-10,y+4),(0,y+1),(10,y-3)],3.4,2.4)
    for y in (274,292,301): stroke([(-6,y+3.5),(-1,y+2)],1.8,.8,(176,116,72,255))
    # cross-guard
    guard=[(-20,246),(-41,250),(-55,242),(-62,253),(-54,267),(-40,261),(-15,266),(16,265),(41,259),(56,264),(62,250),(54,240),(41,247),(20,245)]
    fill(guard,LIGHT); fill([(-62,253),(-54,267),(-40,261),(-15,266),(16,265),(41,259),(56,264),(62,250),(42,254),(16,258),(-16,259),(-42,256)],DARK)
    fill([(-52,247),(-41,253),(-24,250),(-41,251)],WHITE); fill([(24,248),(41,250),(52,245),(41,252)],WHITE); outline(guard,7.2)
    for x in (-47,-34,-29,28,33,46): stroke([(x,262),(x+4,255)],1.9,.6)
    boss=[(0,245),(9,255),(1,266),(-9,256)]; fill(boss,(214,158,54,255)); fill([(0,245),(-9,256),(-2,257)],(246,212,120,255)); outline(boss,4.2)
    # pommel
    disc=[(13.5*math.cos(a*math.pi/7)*(1+.05*math.sin(a*2.3)),327+12.5*math.sin(a*math.pi/7)) for a in range(14)]
    fill(disc,MID); fill([(-9,319),(0,315),(4,318),(-7,327)],WHITE); outline(disc,6.4)
    eye=[(6*math.cos(a*math.pi/4),328+5.6*math.sin(a*math.pi/4)) for a in range(8)]; fill(eye,(214,158,54,255)); outline(eye,3.2)
    return im.resize((W,H),Image.LANCZOS)
