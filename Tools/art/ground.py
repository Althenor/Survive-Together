"""The sign of an empty treasure plot, and the Fortress's paving seen from above."""
from pen import *
WD,WDL,WDD,WDX=(104,78,60,255),(136,106,80,255),(70,52,44,255),(48,36,32,255)
ST,STL,STD,STX=(124,123,119,255),(152,150,143,255),(88,87,88,255),(60,58,62,255)
def wob(r,a=2): return r.uniform(-a,a)
def plot(seed=36):
    """An empty place for a treasure chest: a sign with a coin, and a small heap of earth."""
    s=Pen((-80,-190,80,40),seed,4); r=s.r
    s.shape([(-54,4),(-34,-14),(-6,-20),(26,-17),(52,4),(20,13),(-24,13)],LEATHD,5); s.hatch(-34,2,10,-7,5,14,0); s.shape([(-7,-6),(-6,-90),(6,-91),(8,-5)],WD,5)
    b=[(-56,-82),(-60,-146),(-20,-152),(22,-149),(58,-154),(61,-88),(18,-80),(-22,-84)]; s.shape(b,WDL,6.2); s.fill([(-52,-88),(-20,-90),(18,-86),(56,-93),(57,-102),(-53,-98)],WDD); s.stroke([(-56,-116),(-30,-118)],2,.8); s.stroke([(32,-120),(57,-121)],2,.8)
    c=[(1+25*math.cos(a*math.pi/8),-117+25*math.sin(a*math.pi/8)) for a in range(16)]; s.shape(c,GOLD,5); s.fill([(1+19*math.cos(math.radians(t)),-117+19*math.sin(math.radians(t))) for t in range(-20,110,10)]+[(3,-112)],GOLDD); s.fill([(-16,-124),(-6,-135),(-2,-132),(-11,-120)],GOLDL); s.shape([(1,-128),(9,-117),(1,-105),(-7,-117)],GOLDL,2.6)
    for x in (-50,51): s.dot(x,-138,3.4)
    return s
def plaza(seed=37):
    """Seen from above: a ring of worn cobbles round the Fortress."""
    s=Pen((-210,-210,210,210),seed,4); r=s.r
    for R,n,d in ((186,26,30),(150,21,32)):
        for i in range(n):
            if r.random()<.14: continue
            a0=2*math.pi*(i+.07)/n; a1=2*math.pi*(i+.93)/n; q=lambda a,k:(k*math.cos(a)+wob(r,3),k*math.sin(a)+wob(r,3))
            p=[q(a0,R-d/2),q((a0+a1)/2,R-d/2+1),q(a1,R-d/2),q(a1,R+d/2),q((a0+a1)/2,R+d/2+2),q(a0,R+d/2)]
            s.shape(p,r.choice((ST,STD,(112,108,102,255),(132,127,117,255))),4.4)
            if r.random()<.5: s.stroke([q(a0+.05,R-4),q((a0+a1)/2,R+5)],2,.7)
    return s
