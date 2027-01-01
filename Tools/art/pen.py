"""The pen behind all our drawings: flat tones, uneven black ink, scratchy hatching, nothing quite straight.

A drawing is a Pen with a box (left, top, right, bottom) and a seed, so that it comes out the same every time. y points down.
shape: fill and ink outline. fill: colour only, for light and dark parts. stroke: one pen line. hatch: short scratches.
"""
from PIL import Image, ImageDraw
import math, random
SS=6; INK=(12,10,10,255)
LIGHT,MID,DARK,WHITE,DEEP=(205,206,203,255),(160,161,161,255),(112,112,115,255),(243,243,238,255),(72,71,75,255)
GOLD,GOLDD,GOLDL=(210,154,54,255),(148,100,38,255),(246,212,120,255); RED,REDD=(150,38,36,255),(98,24,28,255); LEATH,LEATHD=(104,64,44,255),(70,42,32,255)
class Pen:
    def __init__(s,box,seed,ss=None):
        s.ss=ss or SS  # how much larger it is drawn first
        s.x0,s.y0,x1,y1=box; s.w,s.h=x1-s.x0,y1-s.y0; s.im=Image.new("RGBA",(s.w*s.ss,s.h*s.ss)); s.d=ImageDraw.Draw(s.im); s.r=random.Random(seed)
    def P(s,p): return [((x-s.x0)*s.ss,(y-s.y0)*s.ss) for x,y in p]
    def fill(s,p,c): s.d.polygon(s.P(p),fill=c)
    def dot(s,x,y,r,c=INK): x,y=s.P([(x,y)])[0]; s.d.ellipse([x-r*s.ss,y-r*s.ss,x+r*s.ss,y+r*s.ss],fill=c)
    def stroke(s,p,w0,w1=None,c=INK,jit=.45):
        w1=w0 if w1 is None else w1; seg=[math.hypot(b[0]-a[0],b[1]-a[1]) for a,b in zip(p,p[1:])]; tot=sum(seg) or 1; done=0; k=s.r.random()*6
        for (a,b),l in zip(zip(p,p[1:]),seg):
            n=max(2,int(l*2.5))
            for i in range(n+1):
                t=(done+l*i/n)/tot; r=(w0+(w1-w0)*t)*(.62+.38*math.sin(math.pi*t))/2+.2
                s.dot(a[0]+(b[0]-a[0])*i/n+jit*math.sin(t*9+k),a[1]+(b[1]-a[1])*i/n+jit*math.cos(t*7+k),r,c)
            done+=l
    def outline(s,p,w=6):
        for a,b in zip(p,p[1:]+p[:1]): s.stroke([a,b],w*s.r.uniform(.85,1.15)); s.dot(a[0],a[1],w*.36)
    def shape(s,p,c,w=6): s.fill(p,c); s.outline(p,w)
    def hatch(s,x,y,dx,dy,n,sx,sy,w=1.9):
        for i in range(n): s.stroke([(x+i*sx,y+i*sy),(x+i*sx+dx+s.r.uniform(-2,2),y+i*sy+dy+s.r.uniform(-1.5,1.5))],w,.5)
    def mail(s,p,w=6):
        """Rows of small rings, clipped to the shape."""
        s.fill(p,DARK); lay=Pen((s.x0,s.y0,s.x0+s.w,s.y0+s.h),7,s.ss); ys=[q[1] for q in p]; xs=[q[0] for q in p]
        y=min(ys); row=0
        while y<max(ys)+6:
            x=min(xs)-(row%2)*4.5
            while x<max(xs)+8:
                cx,cy=lay.P([(x,y)])[0]; lay.d.arc([cx-4.4*s.ss,cy-4.6*s.ss,cx+4.4*s.ss,cy+4.2*s.ss],20,160,fill=INK,width=int(1.7*s.ss)); lay.d.arc([cx-3.4*s.ss,cy-5.2*s.ss,cx+3.4*s.ss,cy+2.0*s.ss],50,130,fill=LIGHT,width=int(1.2*s.ss)); x+=9
            y+=7; row+=1
        m=Image.new("L",s.im.size,0); ImageDraw.Draw(m).polygon(s.P(p),fill=255); s.im.paste(Image.alpha_composite(s.im,lay.im),(0,0),m); s.d=ImageDraw.Draw(s.im); s.outline(p,w)
    def rivet(s,x,y,r=3): s.dot(x,y,r+1.3); s.dot(x,y,r-.2,GOLD); s.dot(x-.8,y-.8,r*.4,GOLDL)
    def save(s,f): s.im.resize((s.w,s.h),Image.LANCZOS).save(f)
flip=lambda p:[(-x,y) for x,y in p]

# Wood, bronze, cord and iron
WOOD,WOODD,WOODL=(132,84,48,255),(88,52,32,255),(182,126,76,255)
DWOOD,DWOODD,DWOODL=(96,60,42,255),(62,38,30,255),(140,92,60,255)
BRZ,BRZD,BRZL=(168,118,58,255),(112,74,38,255),(224,180,104,255); CORD=(226,214,184,255); IRON,IROND,IRONL=(92,93,99,255),(58,58,64,255),(150,152,156,255)
def curve(pts,n=14):
    """Smooth line through the points."""
    out=[]; q=[pts[0]]+pts+[pts[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for i in range(n):
            t=i/n; out.append(tuple(.5*((2*b[k])+(-a[k]+c[k])*t+(2*a[k]-5*b[k]+4*c[k]-d[k])*t*t+(-a[k]+3*b[k]-3*c[k]+d[k])*t**3) for k in(0,1)))
    return out+[pts[-1]]
def ribbon(line,widths,side=0):
    """A band along a line; widths are spread over its length. side -1/1 gives only the left/right part of it."""
    L,R=[],[]
    for i,(x,y) in enumerate(line):
        a,b=line[max(0,i-1)],line[min(len(line)-1,i+1)]; dx,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dx,dy) or 1; nx,ny=-dy/l,dx/l
        t=i/(len(line)-1)*(len(widths)-1); k=min(int(t),len(widths)-2); w=(widths[k]+(widths[k+1]-widths[k])*(t-k))/2
        L.append((x+nx*w*(1 if side<=0 else -.1),y+ny*w*(1 if side<=0 else -.1))); R.append((x-nx*w*(1 if side>=0 else -.1),y-ny*w*(1 if side>=0 else -.1)))
    return L+R[::-1]
def thin(p,k=5): return p[::k]
def arrow(s,a,b,head=1):
    dx,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dx,dy); u=(dx/l,dy/l); n=(-u[1],u[0]); at=lambda t,o:(a[0]+u[0]*t+n[0]*o,a[1]+u[1]*t+n[1]*o)
    s.fill([at(0,-4),at(l-18,-4),at(l-18,4),at(0,4)],INK); s.fill([at(2,-1.9),at(l-18,-1.9),at(l-18,1.9),at(2,1.9)],WOODL)
    for m in(1,-1):
        s.shape([at(6,m*2),at(14,m*12),at(40,m*11),at(46,m*2)],(170,52,44,255) if m<0 else (122,32,32,255),3.4)
        for t in(18,27,36): s.stroke([at(t,m*3),at(t-4,m*10)],1.6,.6)
    s.shape([at(l-22,-9),at(l+2,0),at(l-22,9),at(l-16,0)],LIGHT,4); s.fill([at(l-18,1),at(l-3,0),at(l-19,6)],DARK)
def ell(cx,cy,rx,ry,a0=0,a1=360,n=40): return [(cx+rx*math.cos(math.radians(a0+(a1-a0)*i/n)),cy+ry*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
