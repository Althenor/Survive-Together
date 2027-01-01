"""The heart and star of a kissed frog, and the Pop-Up Spikes."""
from PIL import Image, ImageDraw
import math, random
def charm(pts,mid,light,dark,hatch,seed):
    r=random.Random(seed); K=4; im=Image.new("RGBA",(120*K,120*K)); d=ImageDraw.Draw(im)
    pts=[((x+r.uniform(-.7,.7))*K,(y+r.uniform(-.7,.7))*K) for x,y in pts]
    mask=Image.new("L",im.size); ImageDraw.Draw(mask).polygon(pts,fill=255)
    lay=Image.new("RGBA",im.size,mid); ld=ImageDraw.Draw(lay); light(ld,K); dark(ld,K)
    for x,y,l in hatch: ld.line([(x*K,y*K),((x+l*.5)*K,(y+l)*K)],fill=(20,10,10,255),width=int(1.5*K))
    im.paste(lay,(0,0),mask)
    for i in range(len(pts)):
        a,b=pts[i],pts[(i+1)%len(pts)]; w=K*(3.2+1.6*math.sin(i*.9+seed)); d.line([a,b],fill=(16,10,10,255),width=int(w)); d.ellipse([b[0]-w/2,b[1]-w/2,b[0]+w/2,b[1]+w/2],fill=(16,10,10,255))
    return im.resize((120,120),Image.LANCZOS)
heart=[(60+2.9*16*math.sin(t)**3,57-2.9*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))) for t in [i*2*math.pi/44 for i in range(44)]]
star=[(60+(46 if i%2==0 else 17)*math.sin(i*math.pi/5),60-(46 if i%2==0 else 17)*math.cos(i*math.pi/5)) for i in range(10)]
def heart_():
    return charm(*(heart,(196,52,58,255),lambda d,K:d.ellipse([24*K,20*K,58*K,52*K],fill=(232,104,98,255)),lambda d,K:d.polygon([(64*K,112*K),(110*K,30*K),(118*K,70*K),(80*K,118*K)],fill=(138,30,44,255)),[(84,58,10),(78,68,10),(72,78,9),(92,46,9)],3))
def star_():
    return charm(*(star,(236,180,62,255),lambda d,K:d.polygon([(60*K,10*K),(30*K,60*K),(60*K,62*K)],fill=(255,222,128,255)),lambda d,K:d.polygon([(60*K,64*K),(110*K,40*K),(96*K,110*K)],fill=(190,124,40,255)),[(72,66,8),(80,58,8)],5))
def spikes():
    r=random.Random(9); K=4; im=Image.new("RGBA",(260*K,160*K)); d=ImageDraw.Draw(im)
    def poly(pts,fill,w=3.4):
        pts=[((x+r.uniform(-.8,.8))*K,(y+r.uniform(-.8,.8))*K) for x,y in pts]; d.polygon(pts,fill=fill)
        for i in range(len(pts)):
            a,b=pts[i],pts[(i+1)%len(pts)]; v=K*w*r.uniform(.8,1.25); d.line([a,b],fill=(16,12,10,255),width=int(v)); d.ellipse([b[0]-v/2,b[1]-v/2,b[0]+v/2,b[1]+v/2],fill=(16,12,10,255))
    for x,h,lean in sorted([(30,92,-16),(72,126,-7),(118,112,2),(160,134,6),(206,100,15),(50,64,-22),(140,76,-3),(186,70,10)],key=lambda q:-q[1]):
        b=152; w=11; tip=(x+lean,b-h); m=.34
        poly([(x-w,b),(x-w*.8+lean*.5,b-h*.55),(x+w*.8+lean*.5,b-h*.55),(x+w,b)],(122,84,52,255))
        poly([(x-w*.95+lean*.5,b-h*.52),tip,(x+w*.95+lean*.5,b-h*.52),(x+lean*.5,b-h*.44)],(150,152,156,255))
        d.polygon([((x+2+lean*.5)*K,(b-h*.5)*K),((tip[0])*K,(tip[1]+9)*K),((x+w*.7+lean*.5)*K,(b-h*.52)*K)],fill=(96,98,106,255))
        for k in range(3): d.line([((x-4+k*4)*K,(b-10-k*5)*K),((x-5+k*4)*K,(b-h*.4)*K)],fill=(62,40,26,255),width=int(1.4*K))
    return im.resize((260,160),Image.LANCZOS)
