"""The werewolf's hands: bear-brown fur and long claws of horn."""
from pen import *

FUR,FURD,FURL=(106,86,66,255),(68,54,42,255),(148,124,96,255)
HORN,HORND,HORNL=(214,204,178,255),(160,146,118,255),(246,242,226,255)


def blade(s,a,b,c,w=13,ink=7):
    """One long blade of horn from a over b to the tip c."""
    L=curve([a,b,c],12); W=[w,w*1.05,w*.8,w*.45,1]
    s.fill(ribbon(L,[q+ink for q in W[:-1]]+[1.5]),INK); s.fill(ribbon(L,W[:-1]+[.4]),HORN); s.fill(ribbon(L,[q*.42 for q in W],1),HORND); s.fill(ribbon(L[3:-8],[1,w*.2,w*.2,1]),HORNL)


def hand():
    """As the game wants it: the wrist at 0,0 and the fingers hanging down. One drawing for both hands and every side."""
    s=Pen((-60,-22,60,130),301)
    for a,b,c,w in(((-18,32),(-36,72),(-20,112),15),((4,38),(-4,88),(16,122),16),((23,30),(30,72),(50,100),15)): blade(s,a,b,c,w,10)
    blade(s,(-26,8),(-50,26),(-50,58),13,10)
    o=[(-17,-12),(-10,-6),(-3,-15),(5,-7),(13,-14),(18,-3),(29,8),(34,28),(29,42),(19,38),(13,48),(-3,48),(-7,40),(-13,46),(-27,42),(-33,22),(-27,4)]
    s.fill(o,FUR); s.fill([(13,-14),(18,-3),(29,8),(34,28),(29,42),(19,38),(13,48),(5,48),(14,26),(10,4)],FURD); s.fill([(-26,8),(-18,0),(-15,14),(-22,34),(-29,28)],FURL); s.outline(o,8)
    for x,y in((-7,28),(14,26)): s.stroke([(x,y),(x,y+15)],5,2)
    for x,y in((-12,2),(3,0),(-1,15),(20,10),(-19,18)): s.stroke([(x,y),(x-2,y+9)],3.6,1)
    return s
