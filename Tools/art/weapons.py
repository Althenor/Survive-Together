"""Weapons. The hand is at 0,0. Guns and the crossbow point up, with the trigger on the left."""
from pen import *
def bow(drawn=False):
    s=Pen((-160,-176,70,176) if drawn else (-64,-176,40,176),12)
    bend=14 if drawn else 0; top=curve([(-34-bend*1.6,-150+bend),(-22-bend*1.9,-158+bend),(-10-bend*1.3,-128+bend*.5),(14-bend*.2,-78),(12,-36),(2,-14),(0,0)])
    bot=[(x,-y) for x,y in top][::-1]; line=top+bot[1:]; tips=(top[0],bot[-1]); nock=(-138,-36)
    string=[(tips[0][0]+4,tips[0][1]+2),nock,(tips[1][0]+4,tips[1][1]-2)] if drawn else [(tips[0][0]+4,tips[0][1]+2),(-31,-40),(-32,40),(tips[1][0]+4,tips[1][1]-2)]
    def cord():
        for a,b in zip(string,string[1:]): s.stroke([a,b],6.2,6.2,jit=.2); 
        for a,b in zip(string,string[1:]):
            n=12; s.stroke([(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n+1)],3.4,3.4,CORD,jit=.1)
    cord()
    W=[9,12,16,19,19,18,18,18,19,19,16,12,9]; body=ribbon(line,W); s.fill(body,WOOD); s.fill(ribbon(line,W,1),WOODD); s.fill(ribbon([(x-3,y) for x,y in line[10:60]],[2,4,4,2]),WOODL); s.fill(ribbon([(x-3,y) for x,y in line[-60:-16]],[2,4,4,2]),WOODL)
    s.outline(thin(body,4),5.4)
    for y in(-118,-104,-92,-60,-50,62,74,98,112): 
        x=min(line,key=lambda p:abs(p[1]-y))[0]; s.stroke([(x+8,y),(x-1,y+5)],2,.6)
    grip=[(-10,-27),(12,-27),(11,0),(12,27),(-10,27),(-11,0)]; s.shape(grip,LEATH,5.2); s.fill([(3,-24),(10,-24),(9,0),(10,24),(3,24)],LEATHD)
    for y in(-20,-11,-2,7,16): s.stroke([(-10,y+5),(11,y-2)],3,2.2)
    for y in(-31,31):
        x=2; s.shape([(x-11,y-5),(x+12,y-5),(x+12,y+5),(x-11,y+5)],GOLD,3.6); s.fill([(x-8,y-3),(x-1,y-3),(x-1,y),(x-8,y)],GOLDL)
    for (x,y),m in((tips[0],1),(tips[1],-1)): s.shape([(x-5,y-4*m),(x+9,y-9*m),(x+15,y+2*m),(x+4,y+9*m)],GOLD,3.6)
    if drawn: arrow(s,nock,(52,-9)); s.dot(nock[0]+2,nock[1],4.5)
    return s
def crossbow():
    s=Pen((-96,-206,96,84),21)
    # string, pulled back to the nut, and the steel bow
    prod=curve([(-82,-96),(-62,-122),(-30,-141),(0,-146),(30,-141),(62,-122),(82,-96)]); 
    for m in(-1,1):
        s.stroke([(m*80,-98),(m*40,-76),(0,-52)],6.4,6.4,jit=.2); s.stroke([(m*80,-98),(m*60,-87),(m*40,-76),(m*20,-64),(0,-52)],3.4,3.4,CORD,jit=.1)
    # stirrup
    s.stroke([(-13,-160),(-17,-186),(0,-198),(17,-186),(13,-160)],11,11,jit=.3); s.stroke([(-13,-162),(-16,-185),(0,-195),(16,-185),(13,-162)],5,5,IRONL,jit=.2)
    # wooden stock
    stock=[(-11,-166),(11,-166),(13,-120),(13,-50),(16,-30),(13,10),(12,36),(20,72),(4,79),(-18,74),(-14,38),(-13,10),(-16,-30),(-13,-50),(-13,-120)]
    s.fill(stock,WOOD); s.fill([(3,-166),(11,-166),(13,-120),(13,-50),(16,-30),(13,10),(12,36),(20,72),(4,79),(4,30)],WOODD); s.fill([(-10,-104),(-6,-104),(-6,-60),(-10,-56)],WOODL); s.fill([(-10,0),(-5,0),(-6,34),(-11,60)],WOODL); s.outline(stock,5.8)
    for x,y in((-9,18),(6,30),(-4,48),(8,56),(5,-4)): s.stroke([(x,y),(x+4,y+13)],2,.6)
    w=[8,15,19,22,19,15,8]; b=ribbon(prod,w); s.fill(b,MID); s.fill(ribbon(prod,w,1),DARK); s.fill(ribbon([(x,y-4) for x,y in prod[16:40]],[1,4,4,1]),WHITE); s.outline(thin(b,6),5.4)
    for x in(-58,-49,44,53,62): s.stroke([(x,-121+abs(x)*.02),(x+3,-112)],2,.6)
    for m in(-1,1): s.shape([(m*74,-106),(m*84,-102),(m*87,-90),(m*77,-90)],GOLD,3.6)
    # lashing that holds the bow to the stock
    for a,c in(((-15,-158),(15,-130)),((15,-158),(-15,-130)),((-16,-146),(16,-146))): s.stroke([a,c],9,9,jit=.3); s.stroke([a,c],4.4,4.4,CORD,jit=.2)
    # groove, bolt, nut, trigger
    s.stroke([(0,-122),(0,-56)],4.5,4.5); 
    s.fill([(-3.6,-178),(3.6,-178),(3.6,-58),(-3.6,-58)],INK); s.fill([(-1.7,-176),(1.7,-176),(1.7,-60),(-1.7,-60)],WOODL); s.shape([(-9,-172),(0,-200),(9,-172),(0,-178)],LIGHT,4); s.fill([(1,-194),(7,-174),(1,-178)],DARK)
    for m in(-1,1): s.shape([(m*2,-92),(m*9,-84),(m*9,-66),(m*2,-62)],(170,52,44,255) if m<0 else (122,32,32,255),3)
    nut=[(9.5*math.cos(a*math.pi/5),-48+9*math.sin(a*math.pi/5)) for a in range(10)]; s.shape(nut,GOLD,4); s.dot(-3,-51,2,GOLDL)
    s.stroke([(-10,-20),(-26,0),(-25,34)],8.6,7,jit=.3); s.stroke([(-11,-19),(-25,1),(-24,32)],4,3,IRONL,jit=.2)
    s.shape([(-15,66),(20,64),(21,73),(4,81),(-19,75)],IRON,4.6)
    return s
def arbalest():
    """Winona's Factory Arbalest: painted red, with arms of spring steel, a brass winch and a pressure pipe."""
    RED,REDD,REDL=(168,50,42,255),(116,30,28,255),(206,92,74,255)
    s=Pen((-112,-222,112,88),33)
    prod=curve([(-98,-104),(-76,-136),(-38,-156),(0,-160),(38,-156),(76,-136),(98,-104)])
    for m in(-1,1): s.stroke([(m*96,-106),(m*48,-78),(0,-50)],7,7,jit=.2); s.stroke([(m*96,-106),(m*72,-92),(m*48,-78),(m*24,-64),(0,-50)],3.6,3.6,CORD,jit=.1)
    # stock: red paint over wood, worn off at the edges
    stock=[(-14,-180),(14,-180),(16,-130),(16,-52),(20,-30),(16,12),(15,38),(25,74),(6,82),(-22,77),(-17,40),(-16,12),(-20,-30),(-16,-52),(-16,-130)]
    s.fill(stock,RED); s.fill([(4,-180),(14,-180),(16,-130),(16,-52),(20,-30),(16,12),(15,38),(25,74),(6,82),(5,30)],REDD); s.fill([(-12,-112),(-8,-112),(-8,-62),(-12,-58)],REDL); s.fill([(-12,2),(-7,2),(-8,36),(-14,62)],REDL)
    s.fill([(-19,-36),(-14,-40),(-13,-26)],WOODL); s.fill([(12,40),(18,52),(13,54)],WOODL); s.outline(stock,6)
    # two leaves of spring steel
    w=[9,17,22,26,22,17,9]; b=ribbon(prod,w); s.fill(b,MID); s.fill(ribbon(prod,w,1),DARK); s.fill(ribbon([(x,y-5) for x,y in prod[14:42]],[1,5,5,1]),WHITE); s.outline(thin(b,6),5.6)
    s.stroke([(x,y+3) for x,y in prod[8:48:4]],2.4,2.4,jit=.2)
    for m in(-1,1):
        s.shape([(m*88,-116),(m*101,-112),(m*104,-97),(m*92,-97)],GOLD,3.8)
        s.shape([(m*46,-166),(m*56,-163),(m*52,-137),(m*42,-140)],GOLD,3.6)
    # clamp with rivets that holds the bow
    clamp=[(-25,-176),(25,-176),(27,-142),(-27,-142)]; s.fill(clamp,IRON); s.fill([(4,-176),(25,-176),(27,-142),(4,-142)],DARK); s.fill([(-21,-172),(-6,-172),(-8,-167),(-22,-167)],IRONL); s.outline(clamp,5)
    for x in(-18,18): s.dot(x,-151,3.4,GOLDL)
    # bolt, heavy, with a wide head
    s.fill([(-4.6,-190),(4.6,-190),(4.6,-58),(-4.6,-58)],INK); s.fill([(-2.2,-188),(2.2,-188),(2.2,-60),(-2.2,-60)],IRONL)
    s.shape([(-13,-184),(0,-216),(13,-184),(0,-191)],LIGHT,4.6); s.fill([(1,-208),(10,-186),(1,-191)],DARK)
    # winch: a gear on each side of the nut
    for m,r in((-1,19),(1,15)):
        cx,cy=m*(22+r*.25),-34
        gear=[(cx+(r if k%2 else r*.76)*math.cos(k*math.pi/9),cy+(r if k%2 else r*.76)*math.sin(k*math.pi/9)) for k in range(18)]
        s.shape(gear,GOLD,4.4); s.fill([(cx+r*.5*math.cos(a*math.pi/5)+1,cy+r*.5*math.sin(a*math.pi/5)+1) for a in range(10)],(128,90,36,255)); s.dot(cx,cy,r*.24,INK); s.dot(cx-r*.3,cy-r*.42,2.4,GOLDL)
    nut=[(9.5*math.cos(a*math.pi/5),-50+9*math.sin(a*math.pi/5)) for a in range(10)]; s.shape(nut,IRONL,4)
    # crank on the right, trigger on the left, steel butt
    s.stroke([(27,-34),(44,-16),(41,6)],9,8,jit=.3); s.stroke([(28,-33),(43,-16),(41,4)],4.2,3.8,IRONL,jit=.2); s.shape([(34,4),(48,4),(47,22),(35,22)],LEATH,4)
    s.stroke([(-13,-12),(-30,6),(-29,40)],9,7.4,jit=.3); s.stroke([(-14,-11),(-29,7),(-28,38)],4.2,3.2,IRONL,jit=.2)
    s.shape([(-19,68),(25,66),(26,76),(6,85),(-23,78)],IRON,4.8)
    return s
def sledge():
    s=Pen((-76,-222,76,78),31)
    shaft=[(-9,-150),(9,-150),(10,-60),(9,0),(11,62),(0,68),(-10,62),(-9,0),(-10,-60)]
    s.fill(shaft,WOOD); s.fill([(2,-150),(9,-150),(10,-60),(9,0),(11,62),(0,68),(2,0)],WOODD); s.fill([(-7,-112),(-4,-112),(-4,-52),(-7,-46)],WOODL); s.outline(shaft,5.8)
    for y in(-104,-90,-70,-58,-44): s.stroke([(6,y),(1,y+10)],2,.6)
    grip=[(-12,-24),(12,-25),(12,48),(-12,48)]; s.shape(grip,LEATH,5); s.fill([(4,-22),(10,-22),(10,46),(4,46)],LEATHD)
    for y in range(-19,46,9): s.stroke([(-12,y+6),(12,y-2)],3,2.2)
    s.shape([(-12,56),(12,56),(13,66),(0,73),(-13,66)],IRON,5)
    # the head: a heavy block with two striking faces
    block=[(-44,-196),(44,-198),(46,-134),(-45,-132)]; s.fill(block,MID); s.fill([(-44,-196),(44,-198),(44,-184),(-44,-182)],LIGHT); s.fill([(-45,-148),(46,-150),(46,-134),(-45,-132)],DARK); s.outline(block,6.4)
    for m in(-1,1):
        f=[(m*42,-206),(m*60,-202),(m*69,-190),(m*70,-142),(m*60,-128),(m*42,-124)]; s.fill(f,LIGHT if m<0 else MID); s.fill([(m*42,-142),(m*70,-146),(m*60,-128),(m*42,-124)],DARK); s.fill([(m*58,-198),(m*66,-188),(m*67,-160),(m*60,-156)],WHITE if m<0 else LIGHT); s.outline(f,6.4); s.stroke([(m*57,-201),(m*58,-166),(m*57,-131)],2.8,2)
        s.hatch(m*50,-150,6,8,2,4,-10,1.8)
    band=[(-15,-203),(15,-204),(16,-127),(-15,-126)]; s.shape(band,GOLD,5.4); s.fill([(5,-201),(13,-201),(14,-130),(5,-129)],GOLDD); s.fill([(-11,-198),(-6,-198),(-6,-160),(-11,-152)],GOLDL)
    for y in(-190,-165,-140): s.dot(0,y,4.6); s.dot(0,y,3,IRONL)
    s.fill([(-36,-176),(-24,-177),(-25,-173),(-36,-172)],WHITE); s.stroke([(24,-178),(34,-166),(31,-156)],2.4,.8); s.stroke([(-38,-160),(-28,-154)],2.4,.8); s.hatch(22,-142,5,5,3,7,0,1.8)
    s.shape([(-9,-212),(8,-213),(6,-203),(-7,-203)],WOODD,4.4)
    return s
def gun():
    s=Pen((-48,-214,44,92),41)
    # stock: the belly and the trigger are on the left
    stock=[(-15,-158),(-3,-160),(4,-30),(8,6),(9,30),(4,58),(-2,84),(-30,80),(-27,50),(-15,22),(-14,-10),(-17,-34)]
    s.fill(stock,WOOD); s.fill([(-15,-158),(-11,-158),(-11,-30),(-9,20),(-20,50),(-22,82),(-30,80),(-27,50),(-15,22),(-14,-10),(-17,-34)],WOODD); s.fill([(0,18),(5,30),(1,54),(-4,64),(-3,40)],WOODL); s.outline(stock,5.8)
    for x,y in((-20,58),(-12,46),(-6,70),(-15,70),(-4,20)): s.stroke([(x,y),(x+5,y-12)],2,.6)
    # barrel with a flared muzzle
    bar=[(-9,-176),(-14,-202),(17,-204),(12,-176),(11,-34),(-5,-34)]; s.fill(bar,IRON); s.fill([(5,-176),(8,-203),(17,-204),(12,-176),(11,-34),(4,-34)],IROND); s.fill([(-6,-172),(-2,-172),(-1,-44),(-3,-44)],IRONL); s.outline(bar,5.8)
    s.shape([(-15,-208),(18,-210),(18,-200),(-15,-198)],GOLD,4.4); s.fill([(-11,-205),(0,-206),(0,-203),(-11,-202)],GOLDL)
    for y in(-146,-98,-52): s.shape([(-17,y-5),(14,y-6),(14,y+4),(-17,y+5)],GOLD,4); s.fill([(-13,y-2),(-4,y-3),(-4,y),(-13,y+1)],GOLDL)
    s.stroke([(-20,-166),(-19,-60)],5,5,jit=.3); s.stroke([(-20,-164),(-19,-62)],2,2,WOODL,jit=.2); s.dot(13,-186,3.6); s.dot(13,-186,2,GOLD)
    # lock: plate, pan and the cock that holds the flint
    plate=[(-7,-34),(8,-36),(13,-18),(11,14),(2,26),(-6,12)]; s.shape(plate,MID,4.8); s.fill([(4,-32),(8,-34),(12,-18),(10,13),(3,22)],DARK); s.rivet(1,-20,1.8); s.rivet(2,12,1.8)
    s.shape([(9,-46),(21,-50),(25,-30),(17,-26),(10,-28)],GOLD,4)
    cock=curve([(6,2),(22,4),(31,-8),(28,-22),(19,-26)]); s.stroke(cock,13,10,jit=.3); s.stroke(cock,6.4,4.4,LIGHT,jit=.2); s.shape([(14,-36),(24,-36),(24,-24),(14,-23)],(196,178,150,255),3.6); s.dot(6,1,5.6); s.dot(6,1,3.4,GOLD)
    # trigger guard and butt plate
    guard=curve([(-13,-16),(-30,-10),(-33,8),(-26,22),(-16,26)]); s.stroke(guard,9.5,9.5,jit=.3); s.stroke(guard,4.4,4.4,GOLD,jit=.2); s.stroke([(-14,0),(-24,6)],5.4,4)
    s.shape([(-32,76),(-1,80),(-3,89),(-33,85)],GOLD,4.6)
    return s
def cannon():
    s=Pen((-60,-204,58,84),51)
    pole=[(-9,-70),(10,-70),(10,0),(12,66),(1,74),(-11,68),(-9,0)]; s.fill(pole,DWOOD); s.fill([(3,-70),(10,-70),(10,0),(12,66),(1,74),(3,0)],DWOODD); s.fill([(-6,-40),(-3,-40),(-3,24),(-6,30)],DWOODL); s.outline(pole,5.8)
    for x,y in((5,-30),(0,-14),(6,30),(-2,42),(6,50)): s.stroke([(x,y),(x-3,y+12)],2,.6)
    s.shape([(-12,-22),(12,-23),(12,22),(-12,23)],LEATH,4.8); s.fill([(4,-20),(10,-20),(10,20),(4,20)],LEATHD)
    for y in(-16,-7,2,11): s.stroke([(-12,y+6),(12,y-2)],3,2.2)
    s.shape([(-13,60),(14,59),(13,70),(1,78),(-13,71)],IRON,4.8)
    # the bronze barrel: thicker towards the powder
    b=[(-25,-182),(26,-183),(24,-136),(30,-96),(26,-66),(-24,-65),(-29,-96),(-23,-136)]; s.fill(b,BRZ); s.fill([(8,-182),(26,-183),(24,-136),(30,-96),(26,-66),(8,-65),(12,-110)],BRZD); s.fill([(-20,-176),(-13,-176),(-14,-136),(-19,-100),(-23,-100),(-17,-138)],BRZL); s.outline(b,6.4)
    for y,w in((-144,27),(-106,32)): s.shape([(-w,y-7),(w,y-8),(w+1,y+6),(-w,y+7)],BRZ,5); s.fill([(w*.3,y-5),(w-3,y-5),(w-2,y+3),(w*.3,y+4)],BRZD); s.fill([(-w+4,y-4),(-w*.4,y-4),(-w*.4,y-1),(-w+4,y)],BRZL)
    s.shape([(-31,-198),(33,-199),(33,-180),(-31,-179)],BRZ,5.6); s.fill([(10,-195),(30,-196),(30,-183),(10,-182)],BRZD); s.fill([(-26,-194),(-8,-194),(-8,-189),(-26,-189)],BRZL)
    s.shape([(-15,-78),(16,-79),(15,-58),(-14,-57)],IRON,5); s.fill([(-11,-74),(-3,-74),(-3,-70),(-11,-70)],IRONL); s.rivet(6,-68,2)
    # the hook that gives the gun its name: it catches on a wall and takes the kick
    h=[(-27,-138),(-40,-136),(-51,-122),(-53,-98),(-47,-84),(-42,-99),(-38,-113),(-26,-119)]; s.fill(h,IRON); s.fill([(-27,-136),(-39,-133),(-48,-120),(-50,-104),(-45,-118),(-37,-127),(-27,-130)],IRONL); s.outline(h,5.4)
    s.shape([(-30,-143),(-17,-144),(-17,-114),(-29,-113)],IRON,4.8); s.rivet(-23,-136,2); s.rivet(-23,-121,2)
    # green patches, and the burning match at the touch hole
    for x,y in((-12,-122),(14,-160),(-6,-90)): s.fill([(x,y),(x+7,y-3),(x+9,y+4),(x+2,y+6)],(104,140,110,255))
    s.hatch(18,-130,5,8,3,1,11,1.8); s.stroke([(-8,-166),(-3,-156),(-6,-150)],2.4,.8)
    match=curve([(12,-40),(36,-44),(46,-62),(38,-80),(27,-84)]); s.stroke(match,10,9,jit=.4); s.stroke(match,4.8,4.2,CORD,jit=.3); s.dot(25,-85,8); s.dot(25,-85,5.8,(222,92,36,255)); s.dot(24,-87,3,(255,214,110,255))
    return s
def shot():
    s=Pen((-18,-70,18,70),61); arrow(s,(0,62),(0,-60)); return s
def morning_star():
    """An iron ball with steel spikes, brass studs and a twisted brass band, on a shaft wrapped in leather."""
    s=Pen((-88,-250,88,92),61); cx,cy,R=0,-162,47; RUST,RUSTD=(134,84,56,255),(92,56,42,255)
    at=lambda a,r:(cx+r*math.cos(math.radians(a)),cy+r*math.sin(math.radians(a)))
    def spike(a,r0,r1,w,lit):
        """A steel point away from the middle of the ball, on a small collar."""
        n=(-math.sin(math.radians(a)),math.cos(math.radians(a))); b,t=at(a,r0),at(a,r1); q=lambda p,k:(p[0]+n[0]*k,p[1]+n[1]*k)
        s.shape([q(b,-w),t,q(b,w)],LIGHT if lit else MID,5.2); s.fill([b,at(a,r1-5),q(b,w-1.5)],DARK); c=at(a,r0+4); s.stroke([q(b,-w-1),q(b,w+1)],6.4,6.4,jit=.2)
        if lit: s.stroke([q(at(a,r0+5),-w*.45),q(at(a,r1-10),-.5)],2.2,.8,WHITE,jit=.1)
    def stud(a,r0,r1,w):
        """A blunt brass cone."""
        n=(-math.sin(math.radians(a)),math.cos(math.radians(a))); b,t=at(a,r0),at(a,r1); q=lambda p,k:(p[0]+n[0]*k,p[1]+n[1]*k)
        s.shape([q(b,-w),q(t,-w*.6),q(t,w*.6),q(b,w)],GOLD,4.6); s.fill([b,t,q(t,w*.45),q(b,w*.8)],GOLDD)
    def rope(p,w):
        s.stroke(p,w+5,w+5,jit=.2); s.stroke(p,w,w,GOLD,jit=.1)
        for a,b in zip(p[1::3],p[2::3]): s.stroke([(a[0]-w*.35,a[1]-w*.45),(b[0]+w*.35,b[1]+w*.45)],2.2,1.4,jit=.1)
    # shaft: leather at both ends, bare iron-bound wood between
    shaft=[(-9,-120),(9,-120),(10,-60),(9,0),(11,64),(-11,64),(-9,0),(-10,-60)]; s.fill(shaft,DWOOD); s.fill([(3,-120),(9,-120),(10,-60),(9,0),(11,64),(3,64)],DWOODD); s.fill([(-6,-58),(-3,-58),(-3,-30),(-6,-28)],DWOODL); s.outline(shaft,5.8)
    for y0,y1 in((-118,-66),(-16,54)):
        s.shape([(-12,y0),(12,y0-1),(12,y1),(-12,y1+1)],LEATH,5); s.fill([(4,y0+2),(10,y0+2),(10,y1-2),(4,y1-2)],LEATHD)
        for y in range(y0+6,y1-3,11): s.stroke([(-12,y+8),(-2,y+5),(12,y-3)],3.2,2.2); s.stroke([(-9,y+3),(-3,y+1)],2,.8,(150,98,70,255),jit=.1)
    for y in(-62,-22): # rings with small spikes
        for m in(-1,1): s.shape([(m*12,y-6),(m*24,y-1),(m*12,y+5)],LIGHT if m<0 else MID,4.4)
        s.shape([(-14,y-7),(14,y-8),(14,y+6),(-14,y+7)],IRON,5); s.fill([(-11,y-4),(-1,y-4),(-1,y-1),(-11,y-1)],IRONL); s.shape([(-5,y),(0,y-6),(5,y),(0,y+5)],LIGHT,3)
    rope([(-11,-43),(-4,-41),(4,-42),(11,-45)],4)
    rope([(-12,57),(-4,59),(4,58),(12,55)],4.4); p=[(-13,64),(13,63),(15,71),(1,88),(-14,72)]; s.fill(p,MID); s.fill([(2,64),(13,63),(15,71),(1,88)],DARK); s.fill([(-10,67),(-3,67),(-2,78),(-10,71)],LIGHT); s.outline(p,5.4)
    # the ball, over the points on its far side
    for a,l in((-91,85),(-58,80),(-22,84),(12,82),(44,78),(136,78),(168,84),(-158,86),(-124,81)): spike(a,R-3,l,8.5,a>90 or a<-60)
    for a in(-74,-40,-6,62,116,152,-174,-140): stud(a,R-2,R+14,7.5)
    ball=[at(i*360/26,R+s.r.uniform(-1.1,1.1)) for i in range(26)]; s.fill(ball,IRON)
    s.fill([at(a,R) for a in range(-50,131,12)]+[at(a,R*.62) for a in range(118,-44,-14)],IROND); s.fill([at(a,R-6) for a in range(-172,-98,10)]+[at(a,R-15) for a in range(-104,-170,-12)],IRONL)
    for x,y,k in((-26,-150,1),(8,-190,.9),(22,-146,.8),(-8,-132,.9)): s.fill([(x-9*k,y-3*k),(x-2*k,y-8*k),(x+8*k,y-5*k),(x+10*k,y+3*k),(x+1*k,y+7*k),(x-7*k,y+5*k)],RUST if x<8 else RUSTD)
    s.outline(ball,6.4); s.hatch(24,-136,7,-7,4,4,-5,1.9); s.hatch(-38,-176,5,-7,3,5,-5,1.8); s.stroke([(-36,-146),(-27,-138),(-25,-130)],2.2,.7)
    rope(curve([(-41,-139),(-30,-162),(-8,-183),(24,-202)],9),5.2)
    for a,r in((98,27),(20,30),(-166,36)): x,y=at(a,r); s.dot(x,y,8.4); s.dot(x,y,6,GOLD); s.dot(x+1.4,y+1.6,3.4,GOLDD); s.dot(x-2,y-2,1.7,GOLDL)
    x,y=6,-160; s.dot(x,y,12); s.dot(x,y,9.4,MID); d=[(x,y-9),(x+9,y),(x,y+9),(x-9,y)]; s.shape(d,LIGHT,3.4); s.fill([(x,y),(x+8,y),(x,y+8)],DARK); s.fill([(x-7,y),(x,y-7),(x,y-1)],WHITE)
    return s
