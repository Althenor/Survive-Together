"""The paladin's auras."""
from pen import *
def cross(s,cx,cy,k,c=GOLD,hl=GOLDL,w=5):
    p=[(-5,-26),(5,-26),(6,-7),(20,-8),(20,5),(6,6),(5,26),(-5,26),(-6,6),(-20,5),(-20,-8),(-6,-7)]; p=[(cx+x*k,cy+y*k) for x,y in p]; s.shape(p,c,w); s.stroke([(cx-1.5*k,cy-20*k),(cx-1.5*k,cy-8*k)],3*k,1.5,hl,jit=.1); s.stroke([(cx-14*k,cy-3*k),(cx-5*k,cy-3*k)],3*k,1.5,hl,jit=.1)
def emblem():
    """Lies under the paladin's feet: a ring, four fins and a cross."""
    s=Pen((-130,-130,130,130),31)
    for r,w in((112,15),(84,9)): s.stroke(ell(0,0,r,r),w,w,jit=.7)
    s.stroke(ell(0,0,112,112),7.5,7.5,GOLD,jit=.7); s.stroke(ell(0,0,112,112,190,265,16),3,3,GOLDL,jit=.3); s.stroke(ell(0,0,84,84),4,4,GOLDD,jit=.6)
    for a in range(0,360,30):
        c,d=math.cos(math.radians(a)),math.sin(math.radians(a)); s.stroke([(c*91,d*91),(c*104,d*104)],8.5,5); s.stroke([(c*92,d*92),(c*103,d*103)],3.8,2.2,GOLDL,jit=.1)
    cross(s,0,0,2.1,GOLD,GOLDL,6.4); return s
def mark():
    """One piece of the ring that shows how far the aura reaches: an arc with a small cross."""
    s=Pen((-90,-44,90,44),33)
    for m in(1,-1):
        p=[(m*24,0),(m*48,1.5),(m*76,5)]; s.stroke(p,13,7,jit=.4); s.stroke(p,6,2.6,GOLD,jit=.3)
    cross(s,0,0,1.05,GOLD,GOLDL,5); return s
def shield():
    """A small kite shield that circles the paladin."""
    s=Pen((-44,-54,44,60),35)
    b=[(-32,-42),(-10,-45),(0,-48),(10,-45),(32,-42),(33,-8),(22,24),(0,50),(-22,24),(-33,-8)]
    s.fill(b,LIGHT); s.fill([(0,-48),(10,-45),(32,-42),(33,-8),(22,24),(0,50)],MID); s.fill([(-27,-36),(-18,-38),(-20,-6),(-27,-8)],WHITE); s.outline(b,6.4)
    r=(168,38,34,255); s.shape([(-5,-38),(6,-38),(6,-14),(24,-14),(23,-2),(6,-2),(5,34),(-5,34),(-5,-2),(-24,-2),(-25,-14),(-5,-14)],r,3.4); s.hatch(18,8,-7,8,3,-4,8,1.8); return s
def plus():
    s=Pen((-34,-34,34,34),37); g=(122,196,92,255)
    p=[(-9,-26),(9,-27),(10,-10),(26,-10),(26,8),(10,9),(9,26),(-9,26),(-10,9),(-26,8),(-26,-10),(-10,-10)]; s.shape(p,g,5.6); s.stroke([(-4,-20),(-4,-7),(-19,-6)],3.6,2,(206,240,170,255),jit=.2); return s
def blessing():
    s=Pen((-34,-34,34,34),39); cross(s,0,0,1.0,GOLD,GOLDL,5.4); return s
