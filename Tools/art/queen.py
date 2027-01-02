"""What the Spider Queen leaves and shoots: a puddle of poison, the bubbles over whoever is poisoned, and her spikes."""
from pen import *
SLIME,SLIMED,SLIMEL,FOAM=(104,148,52,255),(66,98,38,255),(164,204,84,255),(222,240,160,255)
CHITIN,CHITIND,CHITINL=(122,104,92,255),(74,60,56,255),(196,180,156,255)
def side_by_side(frames):
    w,h=frames[0].size; out=Image.new("RGBA",(w*len(frames),h)); [out.paste(f,(i*w,0)) for i,f in enumerate(frames)]; return out
def small(p): return p.im.resize((p.w,p.h),Image.LANCZOS)
def blob(rx,ry,seed,wave=0):
    r=random.Random(seed); a=[(r.uniform(.03,.09),r.choice((2,3,4,5,7)),r.uniform(0,6.3)) for _ in range(4)]
    k=lambda t:1+sum(s*math.sin(n*t+p+wave*(.25 if n>3 else 0)) for s,n,p in a)
    return [(rx*k(t)*math.cos(t),ry*k(t)*math.sin(t)) for t in (i*2*math.pi/56 for i in range(56))]
def bubble(s,x,y,r):
    s.dot(x,y,r+2.6); s.dot(x,y,r,SLIMEL); s.dot(x+r*.18,y+r*.2,r*.72,SLIME); s.dot(x-r*.35,y-r*.38,max(1.2,r*.26),FOAM)
def burst(s,x,y,r):
    for a in range(0,360,45):
        c,d=math.cos(math.radians(a)),math.sin(math.radians(a)); s.stroke([(x+c*r*.8,y+d*r*.8),(x+c*r*1.35,y+d*r*1.35)],3.4,1.4)
def puddle(frames=6):
    """Lies flat on the ground, seen from above. Bubbles swell and burst."""
    spots=[(-62,-38,15,0),(38,-66,11,2),(74,18,16,4),(-18,30,19,1),(-88,34,10,3),(28,78,12,5),(4,-22,9,4)]; out=[]
    for f in range(frames):
        s=Pen((-165,-165,165,165),51,3); t=2*math.pi*f/frames; w=math.sin(t)
        edge=blob(138,130,5,w); s.fill(edge,SLIMED); s.outline(edge,7)
        s.fill([(x*.86-3,y*.84-5) for x,y in blob(138,130,5,-w)],SLIME); s.fill([(x*.42-34,y*.3-58) for x,y in blob(138,130,9,w)],SLIMEL)
        s.fill([(x*.2-44,y*.1-68) for x,y in blob(138,130,9,w)],FOAM)
        for x,y,r in((-146,-96,9),(140,-104,7),(148,86,10),(-128,118,6)): bubble(s,x,y,r)
        s.hatch(40,104,-15,9,4,11,-7,2.2); s.hatch(-112,64,13,10,3,12,9,2.2)
        for x,y,r,o in spots:
            k=(f+o)%frames
            if k==frames-1: burst(s,x,y,r)
            else: bubble(s,x,y,r*(.35+.65*k/(frames-2)))
        out.append(small(s))
    return side_by_side(out)
def bubbles(frames=8):
    """Rise from somebody who is poisoned."""
    each=[(-30,0,9),(24,3,11),(-6,5,8),(36,6,7),(-38,4,6)]; out=[]
    for f in range(frames):
        s=Pen((-56,-170,56,10),53,4)
        for x,o,r in each:
            k=((f+o)%frames)/(frames-1); y=-12-140*k; px=x+6*math.sin(k*7+x)
            if k>.92: burst(s,px,y,r)
            else: bubble(s,px,y,r*(.5+.5*min(1,k*2)))
        out.append(small(s))
    return side_by_side(out)
def spike():
    """A spike as long as a man, pointing up, with barbs and a root that is still wet."""
    s=Pen((-46,-190,46,120),55); L=[(-20,92),(-25,40),(-22,-20),(-14,-90),(-5,-150)]; R=[(21,94),(26,44),(21,-16),(12,-88),(5,-150)]; tip=(0,-182)
    for m,y,l in((-1,30,20),(1,4,20),(-1,-34,17),(1,-66,14)):
        x=m*(23 if y>0 else 17); s.shape([(x-m*5,y-9),(x+m*l,y+15),(x-m*5,y+11)],CHITIND,4.6)
    b=L+[tip]+R[::-1]; s.fill(b,CHITIN); s.fill([(2,92)]+[(2,-150),tip]+R[::-1],CHITIND)
    s.fill([(-15,70),(-18,30),(-15,-20),(-9,-84),(-3,-140),(-4,-80),(-8,-10),(-9,66)],CHITINL); s.outline(b,7)
    for y in(66,40,14,-14,-42,-70): s.stroke([(-20+abs(y-20)*.06,y),(0,y+7),(18-abs(y-20)*.06,y-1)],3,1.4)
    s.hatch(6,58,11,-7,6,-.8,-17,2); r=[(-24,84),(-9,98),(1,88),(12,102),(25,86),(19,112),(3,118),(-15,113)]; s.shape(r,SLIME,5); s.stroke([(-14,98),(-9,107)],3,1.5,SLIMEL,jit=.1); return s
