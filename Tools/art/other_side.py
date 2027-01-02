"""The Other Side: what looks back through the gap. A creature of our own, long-legged and narrow-headed."""
from pen import *
BODY,BODYL,BODYD=(44,34,48,255),(78,62,82,255),(26,20,30,255); GLOWR,GLOWL=(214,44,40,255),(255,150,120,255)
def creature():
    s=Pen((-96,-96,96,96),401)
    s.fill(ell(0,66,80,20),INK); s.fill(ell(0,66,70,15),(112,24,26,255)); s.fill(ell(0,67,52,9),(30,10,14,255))
    # smoke behind it
    for x,y,rx,ry in((-44,-58,30,17),(-8,-70,38,19),(38,-60,34,18),(0,-50,62,16)): s.fill(ell(x,y,rx,ry),(70,58,76,255))
    for x,y,rx,ry in((-34,-54,24,10),(26,-56,30,11)): s.fill(ell(x,y,rx,ry),(52,42,58,255))
    def leg(pts,w):
        L=curve(pts,10); W=[w,w*.8,w*.95,w*.55,1.4]; s.fill(ribbon(L,[q+6 for q in W]),INK); s.fill(ribbon(L,W),BODY); s.fill(ribbon(L,W,-1),BODYL)
    for m in(-1,1): # the far legs, then the near ones
        leg([(m*12,-26),(m*40,-52),(m*50,-10),(m*44,50)],8)
        leg([(m*14,-22),(m*56,-44),(m*74,4),(m*72,64)],9)
    for m in(-1,1): leg([(m*12,-14),(m*34,-34),(m*33,18),(m*22,72)],10)
    b=curve([(-22,-20),(-18,-40),(0,-48),(18,-40),(22,-20),(14,0),(0,6),(-14,0),(-22,-20)],7); s.fill(b,BODY); s.fill([p for p in b if p[0]>4]+[(4,-10)],BODYD); s.stroke(b,6,6,jit=.4)
    # a long narrow head hangs down in front
    h=curve([(-13,-18),(-16,2),(-9,24),(-5,42),(0,50),(5,42),(9,24),(16,2),(13,-18),(0,-26),(-13,-18)],6); s.fill(h,BODYL); s.fill([p for p in h if p[0]>1]+[(1,-20)],BODY); s.stroke(h,5.6,5.6,jit=.4)
    for m in(-1,1): s.fill([(m*4,2),(m*12,-7),(m*11,1),(m*6,7)],GLOWR); s.dot(m*8,0,1.6,GLOWL)
    s.stroke([(0,26),(0,46)],3,1.4)
    for y in(28,34,40): s.stroke([(-4,y),(4,y-1)],2,1.4)
    for x,y in((-8,-34),(4,-38),(-12,-26)): s.stroke([(x,y),(x+5,y-6)],2,.6,BODYL)
    def bolt(p): s.stroke(p,6,2,(110,16,20,255)); s.stroke(p,3.4,1.2,GLOWR); s.stroke(p,1.4,.6,GLOWL)
    bolt([(-84,-36),(-68,-20),(-76,-8),(-60,12),(-66,24),(-54,48)]); bolt([(86,-44),(70,-26),(80,-12),(62,6),(70,22),(56,44)]); bolt([(-18,66),(-28,50),(-16,42)]); bolt([(30,64),(44,54),(36,42)])
    return s
