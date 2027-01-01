"""The halberd. Older than pen.py, so it brings its own pen."""
from PIL import Image, ImageDraw
import math, random


def draw():
    SS=6; W,H=150,352; INK=(12,10,10,255); random.seed(23)
    im=Image.new("RGBA",(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(im)
    bend=lambda y: 62+2.6*math.sin((y-10)/340*math.pi*1.2)-1      # the whole sword leans and bows a little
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

    def head(p): return [(x*1.25,146+(y-122)*1.25) for x,y in p]
    WOOD,WOODD,WOODL=(78,54,46,255),(48,33,31,255),(116,82,66,255); GOLD,GOLDD,GOLDL=(210,154,54,255),(148,100,38,255),(246,212,120,255)
    # shaft
    sh=[(-6,140),(7,140),(8,190),(6,240),(8,290),(6,332),(-6,332),(-8,288),(-6,238),(-8,190)]
    fill(sh,WOOD); fill([(2,140),(7,140),(8,190),(6,240),(8,290),(6,332),(1,332),(3,288),(1,238),(3,190)],WOODD); outline(sh,6.6)
    stroke([(-3,166),(-4,196),(-3,222)],2,.8,WOODL); stroke([(-3,296),(-4,318)],2,.8,WOODL)
    for y in (172,186,205,299,312): stroke([(4,y),(1,y+9)],1.8,.5)
    wrap=[(-9,228),(8,224),(9,286),(-8,290)]; fill(wrap,(142,44,38,255)); fill([(3,225),(8,224),(9,286),(3,288)],(96,28,28,255)); outline(wrap,5.4)
    for y in (238,249,260,271,281): stroke([(-9,y+4),(9,y-4)],3.2,2.2)
    foot=[(-10,318),(9,317),(8,331),(1,349),(-7,332)]; fill(foot,GOLD); fill([(3,318),(9,317),(8,331),(1,349)],GOLDD); outline(foot,5.8); stroke([(-6,322),(-4,333)],2.4,1,GOLDL)
    # hook at the back
    hook=head([(-4,92),(-20,86),(-43,96),(-26,101),(-36,116),(-14,113),(-4,120)]); fill(hook,MID); fill(head([(-4,92),(-20,86),(-43,96),(-24,96),(-4,101)]),LIGHT); outline(hook,6.6)
    for x in (-14,-19): stroke(head([(x,112),(x+3,104)]),1.9,.5)
    # blade
    bl=head([(4,72),(22,62),(48,40),(44,58),(58,64),(49,76),(62,88),(50,96),(59,112),(45,113),(46,136),(24,120),(4,118)]); fill(bl,LIGHT)
    fill(head([(4,74),(22,66),(37,54),(36,74),(42,90),(36,106),(36,124),(24,116),(4,114)]),MID); fill(head([(4,97),(20,97),(41,92),(36,106),(36,124),(24,116),(4,114)]),DARK)
    fill(head([(44,50),(41,60),(51,65),(45,68),(40,62)]),WHITE); fill(head([(47,78),(56,88),(50,88)]),WHITE); outline(bl,6.8)
    stroke(head([(37,54),(36,74),(42,90),(36,106),(36,124)]),2.4,1.2)
    for a,b in (((10,80),(24,73)),((12,88),(30,84)),((10,106),(26,110)),((41,70),(47,72)),((43,98),(49,102)),((39,118),(44,122)),((40,80),(47,81)),((22,100),(33,99))): stroke(head([a,b]),2.1,.6)
    # spike
    sp=head([(-7,74),(-10,50),(-3,30),(2,6),(7,32),(13,52),(8,74)]); fill(sp,LIGHT); fill(head([(2,6),(7,32),(13,52),(8,74),(1,74),(2,40)]),DARK); fill(head([(-6,50),(-1,30),(0,34),(-4,56)]),WHITE); outline(sp,6.6); stroke(head([(1,72),(2,40),(2,22)]),2.2,.8)
    for y in (48,56,64): stroke(head([(11,y),(6,y+4)]),1.8,.5)
    # socket and gem
    so=head([(-12,72),(13,71),(11,84),(12,110),(14,122),(-12,123),(-10,109),(-9,85)]); fill(so,GOLD); fill(head([(5,71),(13,71),(11,84),(12,110),(14,122),(6,122)]),GOLDD); fill(head([(-10,74),(3,73),(3,77),(-8,78)]),GOLDL); outline(so,6)
    for y in (81,113): stroke(head([(-10,y),(11,y-1)]),2.4,1.4)
    gem=head([(1,84),(10,96),(1,109),(-8,97)]); fill(gem,(186,28,34,255)); fill(head([(1,84),(-8,97),(1,96)]),(244,112,100,255)); fill(head([(10,96),(1,109),(2,97)]),(120,14,24,255)); outline(gem,4.2)
    return im.resize((W,H),Image.LANCZOS)
