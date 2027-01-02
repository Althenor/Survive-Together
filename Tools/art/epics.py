"""Concept art for the epic cards (Workspace/Design/14-first-epic-cards.md). Nothing here is in the game or packed for it.

  python Tools/art/epics.py [--out folder]     write <repo>/Workspace/Design/concepts/*.png
"""
import argparse
from pathlib import Path
from PIL import Image
from pen import *
import weapons

RED_,RED_D,RED_L=(168,50,42,255),(116,30,28,255),(206,92,74,255)
FUR,FURD,FURL=(104,78,62,255),(66,48,40,255),(146,114,90,255)
CLOTH,CLOTHD=(232,226,208,255),(188,178,154,255); CROSS,CROSSD=(178,40,36,255),(124,26,28,255)
F1,F2,F3=(206,78,34,255),(242,154,48,255),(253,224,124,255)
NIGHT,NIGHTL=(38,42,62,255),(70,78,108,255); MOON,MOOND=(236,178,78,255),(204,140,56,255)
BRASS=(196,146,58,255)


def claw(s,a,b,c,w=13):
    """One long blade of horn from a over b to the tip c."""
    L=curve([a,b,c],12); W=[w,w*1.05,w*.8,w*.45,1]
    s.fill(ribbon(L,[q+7 for q in W[:-1]]+[1.5]),INK); s.fill(ribbon(L,W[:-1]+[.4]),(214,204,178,255)); s.fill(ribbon(L,W,1),(160,146,118,255)); s.fill(ribbon(L[4:-10],[1,w*.22,w*.22,1]),(246,242,226,255))


def paw(mirror=False):
    """The werewolf's hand. The wrist is at 0,0 and the claws point up."""
    s=Pen((-74,-222,74,58),201)
    for a,b,c,w in(((-32,-66),(-54,-126),(-44,-190),13),((-11,-80),(-18,-150),(0,-212),14),((11,-80),(14,-148),(36,-204),14),((31,-66),(42,-120),(64,-168),12)): claw(s,a,b,c,w)
    claw(s,(-34,-22),(-62,-48),(-66,-92),11)
    arm=[(-20,-4),(22,-5),(25,24),(31,50),(16,44),(8,54),(-4,45),(-14,54),(-20,44),(-31,49),(-25,22)]
    s.fill(arm,FUR); s.fill([(8,-5),(22,-5),(25,24),(31,50),(16,44),(8,54),(6,20)],FURD); s.outline(arm,6)
    hand=[(-36,-14),(-44,-34),(-41,-62),(-34,-74),(-25,-68),(-17,-86),(-5,-88),(1,-78),(8,-88),(20,-84),(24,-70),(34,-74),(41,-60),(40,-30),(30,-6),(0,4),(-22,2)]
    s.fill(hand,FUR); s.fill([(14,-82),(20,-84),(24,-70),(34,-74),(41,-60),(40,-30),(30,-6),(0,4),(16,-18),(20,-50)],FURD); s.fill([(-37,-58),(-32,-68),(-27,-58),(-31,-34),(-37,-36)],FURL); s.outline(hand,6.2)
    for x,y in((-14,-76),(7,-76),(25,-64)): s.stroke([(x,y),(x+1,y+24)],3.4,1)
    for x,y in((-26,-26),(-12,-38),(2,-24),(14,-40),(-16,-10),(6,-8),(-10,18),(4,30),(14,14)): s.stroke([(x,y),(x-3,y+10)],2.2,.6)
    return s.im.resize((s.w,s.h),Image.LANCZOS).transpose(Image.FLIP_LEFT_RIGHT) if mirror else s


def sword():
    """Arming sword of a templar: short, straight and plain. Made to hold a line, not to win a duel."""
    s=Pen((-62,-232,62,84),211)
    b=[(0,-222),(9,-202),(13,-150),(15,-40),(-15,-40),(-13,-150),(-8,-202)]
    s.fill(b,LIGHT); s.fill([(0,-222),(9,-202),(13,-150),(15,-40),(1,-40)],MID); s.fill([(9,-190),(13,-150),(15,-40),(9,-40)],DARK)
    s.fill([(-3,-150),(3,-150),(4,-40),(-4,-40)],DARK); s.fill([(-10,-170),(-7,-176),(-8,-90),(-11,-84)],WHITE); s.outline(b,6)
    for y in(-180,-172,-120,-112,-70): s.stroke([(13,y),(6,y+6)],2,.6)
    s.stroke([(-12,-136),(-7,-132)],2,.5)
    g=[(-52,-44),(-52,-28),(-14,-26),(14,-26),(52,-28),(52,-44),(14,-42),(-14,-42)]; s.fill(g,BRASS); s.fill([(-52,-34),(-14,-32),(52,-34),(52,-28),(14,-26),(-14,-26),(-52,-28)],BRZD); s.fill([(-46,-41),(-20,-40),(-20,-37),(-46,-37)],GOLDL); s.outline(g,5.6)
    grip=[(-8,-26),(8,-26),(9,0),(8,32),(-8,32),(-9,0)]; s.fill(grip,CLOTH); s.fill([(2,-26),(8,-26),(9,0),(8,32),(2,32)],CLOTHD); s.outline(grip,5.4)
    for y in(-16,-6,4,14,24): s.stroke([(-8,y+4),(8,y-3)],3,2)
    s.shape(ell(0,50,18,18,0,340,20),BRASS,5.6); s.fill(ell(-5,45,8,8,0,340,14),GOLDL); s.fill([(-4,38),(4,38),(4,46),(12,46),(12,54),(4,54),(4,62),(-4,62),(-4,54),(-12,54),(-12,46),(-4,46)],CROSS)
    return s


def shield():
    """Linen over wood with the red cross, and the marks of everything that has bitten it."""
    s=Pen((-88,-104,88,122),221)
    o=curve([(-70,-82),(0,-92),(70,-82)],8)+curve([(72,-30),(60,28),(34,76),(0,110)],8)+curve([(-34,76),(-60,28),(-72,-30),(-70,-82)],8)
    s.fill(o,CLOTH); s.fill(curve([(18,-90),(70,-82)],4)+curve([(72,-30),(60,28),(34,76),(0,110)],8)+[(18,70),(34,10)],CLOTHD)
    c=[(-15,-90),(15,-90),(15,-32),(68,-32),(66,0),(15,-2),(15,92),(0,107),(-15,92),(-15,-2),(-66,0),(-68,-32),(-15,-32)]
    s.fill(c,CROSS); s.fill([(6,-90),(15,-90),(15,-32),(68,-32),(66,0),(15,-2),(15,92),(0,107),(5,60)],CROSSD)
    for a,b in(((-15,-88),(-15,-32)),((15,-88),(15,-32)),((-15,-2),(-15,90)),((15,-2),(15,90)),((-68,-32),(-15,-32)),((15,-32),(68,-32)),((-66,0),(-15,-2)),((15,-2),(66,0))): s.stroke([a,b],2.6,2)
    s.outline(thin(o,2),8.5); s.stroke(thin(o,2)+[o[0]],3.4,3.4,BRASS,jit=.2)
    s.shape(ell(0,-16,16,16,0,340,20),BRASS,5); s.fill(ell(-5,-21,6,6,0,340,12),GOLDL)
    for x,y in((-54,-66),(54,-66),(-46,38),(46,38)): s.rivet(x,y,3)
    for a,b in(((-48,-56),(-30,-44)),((-52,-48),(-36,-38)),((30,26),(44,10)),((36,32),(48,18)),((-34,44),(-26,60)),((40,-62),(30,-48))): s.stroke([a,b],3.4,1)
    for p in([(-73,-20),(-62,-14),(-72,-6)],[(52,46),(42,42),(46,56)]): s.fill(p,(0,0,0,0)); s.stroke(p,4.4,4.4)
    return s


def scoped():
    """The Flintlock Repeater with a longer barrel, and a brass spyglass on top: the side of the hammer, away from the trigger."""
    g=weapons.gun(); s=Pen((-52,-262,66,92),231); k=s.ss
    bar=[(-7,-236),(9,-237),(11,-170),(-8,-170)]; s.fill(bar,IRON); s.fill([(3,-236),(9,-237),(11,-170),(3,-170)],IROND); s.fill([(-4,-232),(-1,-232),(-1,-172),(-4,-172)],IRONL); s.outline(bar,5.4)
    s.shape([(-12,-250),(14,-251),(13,-232),(-11,-231)],IRON,5); s.dot(-3,-241,2.6); s.dot(6,-241,2.6)
    s.im.alpha_composite(g.im,((g.x0-s.x0)*k,(g.y0-s.y0)*k))
    for y in(-142,-90): s.shape([(9,y-5),(40,y-6),(40,y+4),(9,y+5)],IRON,4)
    t=[(26,-180),(50,-180),(47,-154),(46,-72),(50,-56),(26,-56),(30,-72),(29,-154)]; s.fill(t,BRASS); s.fill([(40,-180),(50,-180),(47,-154),(46,-72),(50,-56),(40,-56)],BRZD); s.fill([(31,-172),(34,-172),(34,-66),(32,-66)],GOLDL); s.outline(t,5.4)
    s.shape([(23,-192),(53,-192),(53,-178),(23,-178)],BRASS,5); s.fill([(28,-189),(42,-189),(42,-185),(28,-185)],(150,206,214,255)); s.shape([(25,-60),(51,-60),(51,-48),(25,-48)],IRON,4.6)
    for y in(-146,-118,-84): s.stroke([(29,y),(47,y)],3,3,jit=.2)
    return s


def missile():
    s=Pen((-26,-66,26,70),241)
    for x,l in((-7,58),(0,66),(7,56)): s.fill([(x-5,34),(x+5,34),(x,l)],F1)
    s.fill([(-6,34),(6,34),(0,58)],F2); s.fill([(-3,34),(3,34),(0,48)],F3)
    for m in(-1,1): s.shape([(m*8,8),(m*20,24),(m*20,36),(m*8,28)],RED_D if m>0 else RED_,4.2)
    b=[(-9,-34),(9,-34),(10,30),(-10,30)]; s.fill(b,LIGHT); s.fill([(3,-34),(9,-34),(10,30),(3,30)],MID); s.fill([(-6,-30),(-3,-30),(-3,20),(-6,20)],WHITE); s.outline(b,5)
    n=curve([(-10,-32),(-7,-50),(0,-60),(7,-50),(10,-32)],6); s.fill(n,RED_); s.fill([p for p in n if p[0]>=1]+[(2,-32)],RED_D); s.outline(n,5)
    s.shape([(-11,-10),(11,-11),(11,-3),(-11,-2)],BRASS,3.6); s.shape([(-7,29),(7,29),(8,37),(-8,37)],IRON,4); return s


def launcher():
    """The Factory Arbalest rebuilt: no bow, a rail and five tubes that turn."""
    s=Pen((-76,-206,76,90),251)
    stock=[(-14,-110),(14,-110),(16,-52),(20,-30),(16,12),(15,38),(25,74),(6,82),(-22,77),(-17,40),(-16,12),(-20,-30),(-16,-52)]
    s.fill(stock,RED_); s.fill([(4,-110),(14,-110),(16,-52),(20,-30),(16,12),(15,38),(25,74),(6,82),(5,30)],RED_D); s.fill([(-12,2),(-7,2),(-8,36),(-14,62)],RED_L); s.fill([(12,40),(18,52),(13,54)],WOODL); s.outline(stock,6)
    for x in(-37,37,-19,19,0): # the tubes, the middle one in front
        y=-170 if x==0 else -162 if abs(x)==19 else -150
        s.shape([(x-6,y+2),(x,y-26),(x+6,y+2)],RED_,4)
        t=[(x-11,y),(x+11,y),(x+11,-78),(x-11,-78)]; s.fill(t,IRON); s.fill([(x+2,y),(x+11,y),(x+11,-78),(x+2,-78)],IROND); s.fill([(x-8,y+6),(x-5,y+6),(x-5,-84),(x-8,-84)],IRONL); s.outline(t,5)
        s.shape([(x-13,y-3),(x+13,y-4),(x+13,y+8),(x-13,y+9)],BRASS,4)
    for y in(-128,-92): s.shape([(-52,y-6),(52,y-7),(52,y+6),(-52,y+7)],BRASS,4.8); s.fill([(-46,y-3),(-10,y-4),(-10,y-1),(-46,y)],GOLDL)
    for x in(-44,-22,0,22,44): s.dot(x,-92,2.6)
    for m in(-1,1):
        c=(m*27,-48); pts=[]
        for i in range(20): r=14 if i%2 else 10; a=i*math.pi/10; pts.append((c[0]+r*math.cos(a),c[1]+r*math.sin(a)))
        s.shape(pts,BRASS,4.4); s.dot(c[0],c[1],4.6)
    pipe=curve([(44,-78),(58,-40),(44,-6),(18,2)]); s.stroke(pipe,11,11,jit=.3); s.stroke(pipe,5.4,5.4,MID,jit=.2)
    s.shape(ell(38,8,13,13,0,340,18),CLOTH,4.6); s.stroke([(38,8),(45,0)],3.4,1.4,CROSS); s.dot(38,8,2.4)
    s.shape([(-20,74),(25,71),(28,82),(-22,86)],IRON,5); return s


def tongue(s,x,y,k,lean=0):
    f=lambda p:[(x+a*k+lean*(-b)*k*.3,y+b*k) for a,b in p]
    s.shape(f([(-18,4),(-22,-14),(-13,-28),(-10,-44),(0,-32),(4,-62),(13,-36),(19,-42),(20,-16),(18,4)]),F1,4.6)
    s.fill(f([(-11,2),(-14,-12),(-6,-24),(1,-20),(4,-42),(10,-22),(13,-8),(10,2)]),F2); s.fill(f([(-5,2),(-5,-8),(2,-22),(6,-8),(4,2)]),F3)


def ring():
    """Willow's ring as it lies on the ground around her."""
    s=Pen((-190,-130,190,112),261)
    s.fill(ell(0,0,166,84)+ell(0,0,140,66,360,0),(60,34,28,255)); s.stroke(ell(0,0,153,75),8,8,F1,jit=1.4); s.stroke(ell(0,0,153,75),3,3,F3,jit=1)
    spots=sorted(((i*2*math.pi/22+.1) for i in range(22)),key=math.sin)
    for i,a in enumerate(spots): tongue(s,153*math.cos(a),75*math.sin(a)+6,(.72+.2*((i*7)%5)/4)*(1+.18*math.sin(a)),math.cos(a)*.5)
    return s


# ---- the pictures on the cards
def disc(s,r,c,edge=7): s.fill(ell(0,0,r,r),c); s.outline(thin(ell(0,0,r,r,0,351),3),edge)


def icon_stare():
    s=Pen((-88,-88,88,88),271); disc(s,70,NIGHT); s.fill(ell(0,0,70,70,20,110)+ell(0,0,54,54,110,20),(26,28,44,255))
    e=curve([(-54,4),(-28,-26),(4,-33),(34,-22),(56,4)],8)+curve([(56,4),(30,26),(0,32),(-30,24),(-54,4)],8); s.fill(e,(238,232,214,255)); s.fill(curve([(-50,2),(-28,-22),(4,-30),(34,-19),(52,2)],8)+curve([(52,2),(20,-14),(-18,-14),(-50,2)],8),(190,182,160,255)); s.outline(thin(e,5),6)
    s.shape(ell(1,0,22,23,0,340,24),(120,150,156,255),5); s.dot(1,0,10); s.dot(-6,-8,4.4,WHITE)
    for x,y in((-34,10),(-28,16),(36,10),(30,16)): s.stroke([(x,y),(x*.72,y*.5)],2,.8,CROSS)
    for a in range(4):
        c_,d=math.cos(a*math.pi/2),math.sin(a*math.pi/2); s.stroke([(c_*82,d*82),(c_*40,d*40)],7.4,7.4,jit=.2); s.stroke([(c_*82,d*82),(c_*41,d*41)],3.2,3.2,BRASS,jit=.1)
    s.stroke(ell(0,0,71,71),13,13,jit=.2); s.stroke(ell(0,0,71,71),6.4,6.4,BRASS,jit=.1); return s


def icon_hearth():
    s=Pen((-88,-92,88,84),281)
    tongue(s,-58,64,.9,-.5); tongue(s,58,64,.9,.5); tongue(s,-36,10,.8,-.3); tongue(s,40,8,.8,.3)
    h=[(-50,70),(-50,-8),(-64,-6),(0,-70),(64,-6),(50,-8),(50,70)]; s.fill(h,(156,92,72,255)); s.fill([(0,-70),(64,-6),(50,-8),(50,70),(26,70),(26,-10)],(112,62,54,255)); s.outline(h,7)
    for y in(8,26,44): 
        for x in(-44,34): s.stroke([(x,y),(x+10,y)],2.4,2)
    roof=[(-72,2),(0,-72),(72,2)]; s.stroke(roof,15,15,jit=.3); s.stroke(roof,7.4,7.4,WOOD,jit=.3)
    arch=[(-28,70),(-28,26)]+curve([(-28,26),(-18,6),(0,0),(18,6),(28,26)],6)+[(28,70)]; s.shape(arch,(44,26,26,255),5.4)
    # she is the fire: two eyes and a grin in it
    tongue(s,0,68,1.05); s.dot(-6,42,3.4); s.dot(7,42,3.4); s.stroke(curve([(-8,52),(0,58),(9,52)],6),3.4,2.6)
    s.stroke([(-76,72),(76,72)],7,6); return s


def icon_wolf():
    s=Pen((-88,-88,88,88),291); disc(s,74,NIGHT); s.fill(ell(2,-10,58,58),MOON); s.fill(ell(2,-10,58,58,-60,110)+ell(-10,-10,56,58,110,-60),MOOND); s.stroke(ell(2,-10,58,58),4.4,4,jit=.3)
    for x,y,r in((26,-42,6),(-28,-34,6),(44,-8,5)): s.fill(ell(x,y,r,r*.8),MOOND)
    for x,high,lean in((-36,34,-10),(0,52,-2),(36,34,8)): claw(s,(x,36),(x+lean*1.6,36-high),(x+lean*.4+6,26-high*1.75),15)
    p=curve([(-52,84),(-54,50),(-42,28),(-30,34),(-22,20),(-10,18),(0,28),(10,18),(22,22),(30,34),(42,30),(50,52),(46,84)],5); s.fill(p,FUR); s.fill([(20,26),(30,34),(42,30),(50,52),(46,84),(10,84),(24,56)],FURD); s.stroke(p,7,7,jit=.5)
    for x,y in((-38,50),(-24,60),(-8,44),(8,62),(22,46),(-14,74)): s.stroke([(x,y),(x-3,y+11)],2.6,.8)
    for m in(1,-1): s.stroke([(-64*m,-52),(-46*m,-34)],2,1,NIGHTL)
    return s


def small(pic,scale,turn=0):
    im=pic.im.resize((round(pic.w*scale*SS),round(pic.h*scale*SS)),Image.LANCZOS); return im.rotate(turn,Image.BICUBIC,expand=True)


def icon_queue():
    s=Pen((-88,-88,88,88),301)
    w=small(sword(),.62,-42); s.im.alpha_composite(w,(round((s.w*SS-w.width)/2),round((s.h*SS-w.height)/2)))
    h=small(shield(),.62); s.im.alpha_composite(h,(round((s.w*SS-h.width)/2),round((s.h*SS-h.height)/2+4*SS)))
    return s


def icon_top():
    s=Pen((-88,-88,88,88),311); disc(s,74,(96,60,66,255)); s.fill(ell(0,0,70,70,180,360),(188,98,58,255)); s.fill(ell(0,4,70,40,180,360),(226,150,70,255))
    m=[(-70,30),(-44,2),(-32,8),(-4,-40),(8,-30),(28,2),(40,-4),(71,30),(56,50),(30,68),(0,74),(-30,68),(-56,50)]; s.fill(m,(86,84,98,255)); s.fill([(-4,-40),(8,-30),(28,2),(40,-4),(71,30),(56,50),(30,68),(14,72),(6,20)],(56,54,68,255))
    s.fill([(-4,-40),(8,-30),(19,-12),(9,-16),(4,-6),(-5,-16),(-18,-12)],CLOTH); s.stroke(m[:8],6.6,6.6,jit=.5); s.stroke(ell(0,0,74,74),7,7,jit=.3)
    for i,(x,y) in enumerate(((-62,-20),(-46,-44),(-20,-62),(24,-60),(52,-36))): # five in a row, on their way down to the top
        q=small(missile(),.34,math.degrees(math.atan2(x-2,y+34))); s.im.alpha_composite(q,(round((x-s.x0)*SS-q.width/2),round((y-s.y0)*SS-q.height/2)))
    return s


CONCEPTS = {"wolfgang_claw_left": paw, "wolfgang_claw_right": lambda: paw(True), "wurt_templar_sword": sword, "wurt_templar_shield": shield, "wilson_scoped_flintlock": scoped,
            "winona_mountaintop": launcher, "winona_micro_missile": missile, "willow_ring_of_fire": ring,
            "card_1000_yard_stare": icon_stare, "card_no_fireplace_like_home": icon_hearth, "card_no_way_back": icon_wolf, "card_please_form_a_queue": icon_queue, "card_the_mountaintop": icon_top}


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("--out", type=Path, default=Path(__file__).resolve().parents[2] / "Workspace/Design/concepts")
    out = a.parse_args().out
    out.mkdir(parents=True, exist_ok=True)
    for name, make in CONCEPTS.items():
        im = make()
        im = im if isinstance(im, Image.Image) else im.im.resize((im.w, im.h), Image.LANCZOS)
        im.save(out / f"{name}.png", optimize=True)
        print(name, im.size)


if __name__ == "__main__":
    main()
