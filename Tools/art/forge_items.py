"""Things from the Forge that only need an icon."""
from pen import *
def collar():
    s=Pen((-72,-58,72,62),51); B=(104,62,38,255); BD=(74,42,26,255); BL=(148,94,58,255)
    back=ell(0,-10,52,24,180,360); s.stroke(back,22,22,jit=.3); s.stroke(back,12,12,BD,jit=.2)
    out_=ell(0,-8,58,40,0,180); inn=ell(0,-10,46,18,180,0); p=out_+inn; s.fill(p,B); s.fill(ell(0,-8,58,40,0,70)+ell(0,-10,46,18,70,0),BD); s.fill(ell(0,-7,53,30,115,165,10)+ell(0,-7,49,24,165,115,10),BL); s.outline(p,2.6); s.stroke(out_,6.4,6.4,jit=.5); s.stroke(ell(0,-10,46,18,0,180),5,5,jit=.4)
    for a in(160,132,104,76,48,20):
        r=math.radians(a); x,y=52*math.cos(r),-8+31*math.sin(r); dx,dy=math.cos(r)*.9,math.sin(r)*.75+.25; n=(-dy,dx)
        t=[(x+n[0]*9,y+n[1]*9),(x+dx*21,y+dy*21),(x-n[0]*9,y-n[1]*9)]; s.shape(t,LIGHT,4.6); s.fill([(x-n[0]*7,y-n[1]*7),(x+dx*17,y+dy*17),(x,y)],MID); s.dot(x,y,3)
    s.shape(ell(0,34,13,13,0,345,20),GOLD,5); s.fill(ell(-3,31,5,5,0,345,12),GOLDL); return s
def oil():
    s=Pen((-70,-84,70,66),17)
    # the long spout, leaning to the right, with a drop of oil
    sp=[(-10,-28),(8,-28),(44,-66),(38,-72)]; s.fill(sp,GOLD); s.fill([(2,-28),(8,-28),(44,-66),(41,-69)],GOLDD); s.outline(sp,5.4)
    drop=[(54,-64),(61,-48),(60,-38),(53,-34),(46,-39),(47,-50)]; s.shape(drop,(58,44,26,255),4.4); s.dot(51,-44,2.4,GOLDL)
    s.shape([(-15,-34),(13,-35),(15,-22),(-17,-21)],MID,4.8)
    # a round body on a flat foot
    b=[(-16,-22),(14,-23),(36,-4),(45,24),(44,44),(-46,45),(-47,24),(-37,-3)]
    s.fill(b,GOLD); s.fill([(6,-22),(14,-23),(36,-4),(45,24),(44,44),(16,44),(20,14)],GOLDD); s.fill([(-26,-6),(-16,-14),(-24,12),(-28,34),(-38,34),(-38,14)],GOLDL); s.outline(b,6.4)
    s.shape([(-52,42),(50,41),(49,54),(-51,55)],MID,5.4); s.fill([(-44,45),(-8,45),(-8,49),(-44,49)],WHITE)
    for a,c in(((-24,6),(25,4)),((-32,30),(34,28))): s.stroke([a,c],2.8,1.8)
    s.hatch(24,8,8,8,3,3,9,2); s.hatch(-6,20,7,7,3,8,1,1.8)
    h=[(-36,2),(-56,-4),(-62,14),(-56,30),(-44,30)]; s.stroke(h,8.6,8.6,jit=.3); s.stroke(h,3.8,3.8,GOLDL,jit=.2)
    return s
