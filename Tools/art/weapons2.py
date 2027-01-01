"""Revolver, Fire Brigade Whistle and the werewolf's claw marks. The hand is at 0,0."""
from pen import *
REDP,REDD,REDL=(176,44,38,255),(118,28,28,255),(222,92,72,255); FLAME,FLAME2,FLAME3=(226,96,34,255),(250,176,60,255),(255,236,150,255)
def revolver():
    s=Pen((-64,-176,46,66),71)
    # grip, curving away from the trigger side... the trigger is on the left
    grip=[(-4,-44),(20,-46),(24,-20),(16,10),(8,44),(-20,48),(-26,34),(-12,6),(-6,-18)]
    s.fill(grip,DWOOD); s.fill([(12,-44),(20,-46),(24,-20),(16,10),(8,44),(-4,46),(6,8),(12,-18)],DWOODD); s.fill([(-2,-16),(3,-16),(-6,12),(-16,32),(-20,32),(-8,6)],DWOODL); s.outline(grip,5.8)
    for a,b in(((-4,2),(14,-8)),((-10,14),(10,4)),((-15,26),(8,14)),((-18,38),(4,26))): s.stroke([a,b],2.2,1)
    s.shape([(-27,38),(10,34),(9,49),(-20,54)],GOLD,4.4); s.fill([(-22,42),(-8,40),(-8,43),(-21,46)],GOLDL)
    # barrel with the loading lever below it (left)
    bar=[(-4,-166),(16,-167),(17,-92),(-5,-91)]; s.fill(bar,IRON); s.fill([(8,-166),(16,-167),(17,-92),(8,-92)],IROND); s.fill([(-1,-160),(3,-160),(3,-98),(-1,-98)],IRONL); s.outline(bar,5.6)
    s.shape([(-15,-134),(-7,-136),(-7,-92),(-15,-90)],IRON,4.4); s.shape([(-17,-140),(-5,-142),(-5,-131),(-17,-129)],GOLD,3.8)
    s.shape([(-7,-171),(19,-172),(19,-160),(-7,-159)],GOLD,4.4); s.fill([(-3,-168),(6,-169),(6,-166),(-3,-165)],GOLDL); s.shape([(17,-163),(25,-160),(17,-152)],IRON,3.6)
    # frame and cylinder
    fr=[(-20,-94),(22,-96),(25,-40),(8,-34),(-20,-38)]; s.fill(fr,BRZ); s.fill([(14,-95),(22,-96),(25,-40),(14,-36)],BRZD); s.outline(fr,5.8)
    cy=[(-25,-88),(13,-90),(15,-52),(-25,-50)]; s.fill(cy,IRON); s.fill([(2,-90),(13,-90),(15,-52),(3,-51)],IROND); s.fill([(-20,-84),(-14,-84),(-14,-56),(-20,-55)],IRONL); s.outline(cy,5.6)
    for x in(-9,3): s.stroke([(x,-86),(x+1,-68)],4.4,3)
    for x in(-18,-4,9): s.dot(x,-54,2.6)
    # hammer at the back (right), trigger and guard at the front (left)
    ham=curve([(18,-44),(30,-46),(36,-58),(30,-66)]); s.stroke(ham,11,8,jit=.3); s.stroke(ham,5,3.4,IRONL,jit=.2)
    guard=curve([(-18,-42),(-36,-36),(-40,-18),(-28,-4),(-10,-6)]); s.stroke(guard,9,9,jit=.3); s.stroke(guard,4.2,4.2,GOLD,jit=.2); s.stroke([(-15,-32),(-26,-24),(-25,-16)],5.4,4)
    s.rivet(6,-42,2)
    return s
def flame(s,x,y,k,lean=0,seed=0):
    f=lambda pts:[(x+px*k+lean*(-py)*k*.25,y+py*k) for px,py in pts]
    s.shape(f([(-22,4),(-27,-16),(-17,-34),(-15,-50),(-5,-38),(2,-74),(12,-46),(20,-54),(23,-26),(28,-12),(20,6),(0,12)]),FLAME,5.2)
    s.fill(f([(-14,2),(-17,-14),(-9,-28),(-4,-22),(2,-50),(9,-30),(15,-24),(16,-8),(11,4)]),FLAME2); s.fill(f([(-7,2),(-8,-10),(1,-28),(7,-10),(5,3)]),FLAME3)
def whistle():
    s=Pen((-66,-262,72,84),81)
    shaft=[(-8,-112),(9,-112),(10,-40),(9,10),(11,66),(1,76),(-10,68),(-9,10),(-10,-40)]
    s.fill(shaft,REDP); s.fill([(3,-112),(9,-112),(10,-40),(9,10),(11,66),(1,76),(3,10)],REDD); s.fill([(-6,-100),(-3,-100),(-3,-40),(-6,-34)],REDL); s.outline(shaft,5.8)
    for y in(-84,-62,-44): s.stroke([(6,y),(1,y+9)],2,.6)
    s.shape([(-12,-24),(12,-25),(12,26),(-12,27)],LEATH,5); s.fill([(4,-22),(10,-22),(10,24),(4,24)],LEATHD)
    for y in range(-18,24,9): s.stroke([(-12,y+6),(12,y-2)],3,2.2)
    for y in(-32,34): s.shape([(-13,y-5),(14,y-6),(14,y+5),(-13,y+6)],GOLD,4); s.fill([(-9,y-2),(0,y-3),(0,y),(-9,y+1)],GOLDL)
    s.shape([(-13,60),(14,59),(13,71),(1,80),(-13,72)],GOLD,4.8)
    flame(s,6,-176,.95,.25)
    # the whistle: a round body with the pea slot, and the mouthpiece to the left
    mouth=[(-56,-168),(-10,-172),(-8,-146),(-56,-146)]; s.fill(mouth,GOLD); s.fill([(-56,-154),(-8,-155),(-8,-146),(-56,-146)],GOLDD); s.fill([(-50,-165),(-16,-168),(-16,-164),(-50,-161)],GOLDL); s.outline(mouth,5.6)
    s.shape([(-62,-171),(-52,-172),(-52,-143),(-62,-143)],BRZ,4.8)
    c=[(12+33*math.cos(a*math.pi/10),-140+33*math.sin(a*math.pi/10)) for a in range(20)]; s.fill(c,GOLD); s.fill([(12+33*math.cos(a*math.pi/10),-140+33*math.sin(a*math.pi/10)) for a in range(-3,10)]+[(6,-122),(22,-132)],GOLDD); s.outline(c,6.2)
    s.fill([(-10,-156),(2,-164),(6,-160),(-6,-151)],GOLDL)
    s.shape([(-4,-176),(18,-178),(20,-160),(-2,-158)],(60,34,26,255),4.4); s.dot(9,-164,6.5); s.dot(9,-164,4.4,REDP); s.dot(7.6,-165.6,1.6,REDL)
    s.dot(14,-136,10.5); s.dot(14,-136,7.6,REDP); s.stroke([(10,-136),(18,-136)],2.6,2.6,GOLDL); s.stroke([(14,-140),(14,-132)],2.6,2.6,GOLDL)
    s.shape([(-12,-116),(13,-117),(16,-103),(-14,-102)],GOLD,4.8); s.fill([(-8,-113),(1,-114),(1,-110),(-8,-109)],GOLDL)
    ring=curve([(42,-128),(56,-122),(56,-106),(44,-104)]); s.stroke(ring,8.4,8.4,jit=.3); s.stroke(ring,3.6,3.6,GOLDL,jit=.2)
    return s
def claws():
    s=Pen((-110,-90,110,90),91)
    for x,k in((-66,.82),(-22,1),(22,1),(66,.82)):
        L=curve([(x-16,70*k),(x-2,20),(x+4,-26*k),(x+22,-80*k)]); w=[1,15,19,12,1]
        s.fill(ribbon(L,[q+6 for q in w]),INK); s.fill(ribbon(L,w),(206,44,38,255)); s.fill(ribbon(L[8:-6],[1,6,7,1]),(255,236,226,255))
    return s
