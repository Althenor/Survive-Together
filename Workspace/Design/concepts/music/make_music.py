"""Our own version of the last part of Mozart's Symphony No. 25, first movement: Mutopia's notes (public domain)
with its loud and soft markings, played by the MuseScore General samples (MIT)."""
import re,random,sys
sys.path.insert(0,sys.argv[1])
import mido
SRC="midi/Symphony25_1.mid"; LY="lys/Symphony25_1-lys/"; BPM=155
PARTS=["oboi","cornib","cornig","violinoone","violinotwo","viola","cellobasso"] # the file's tracks 1 to 7
def parse(name):
    """Loudness changes and tremolos of one part, in quarters from the first bar, without repeats"""
    s=re.sub(r"%.*","",open(LY+name+".ly",encoding="utf-8").read()); s=s[s.index(r"\time 4/4")+9:]
    s=re.sub(r"[_^]?\\markup\s*\{[^{}]*(\{[^{}]*\}[^{}]*)*\}","",s)
    s=re.sub(r"<<\s*\{(.*?)\}\s*\\\\\s*\{.*?\}\s*>>",r" \1 ",s,flags=re.S)
    s=re.sub(r"\\appoggiatura\s+\S+","",s); s=re.sub(r"\\(staccato|rest|repeat volta 2|bar \"[^\"]*\")","",s); s=re.sub(r"\[\d+\]","",s)
    t=0.; dur=1.; dyn=[]; trem=[]; last=0.
    for m in re.finditer(r"\\(pp|p|ff|fp|f|<|!)(?![a-z])|(<[^<>]+>|[a-gr](?:is|es|s)?(?:is|es)?[',]*[!?]?|R)(\d+)?(\.*)(?::(\d+))?(?=[\s()~\\{}^_\-]|$)",s):
        if m.group(1): dyn.append((last,m.group(1))); continue
        if m.group(3): dur=4/int(m.group(3)); dur*=1.5 if m.group(4) else 1
        last=t
        if m.group(5): trem.append((t,dur))
        t+=dur
    return t/4,dyn,trem
mid=mido.MidiFile(SRC); tracks=[]
for tr in mid.tracks[1:]:
    now=0; on={}; notes=[]
    for e in tr:
        now+=e.time
        if e.type=="note_on" and e.velocity: on.setdefault(e.note,[]).append(now/384)
        elif e.type in("note_on","note_off") and on.get(e.note): notes.append((on[e.note].pop(0),now/384,e.note))
    tracks.append(sorted(notes))
v=tracks[3]; head=[round(a*2) for a,b,p in v if a<4][:6]; theme=[p for a,b,p in v if a<16]
starts=[bar for bar in range(164,290) if [p for a,b,p in v if bar*4<=a<bar*4+16]==theme]
info={n:parse(n) for n in PARTS}
late=214-info["oboi"][0]; info["oboi"]=(214,[(x+late*4,d) for x,d in info["oboi"][1]],info["oboi"][2]) # its solos in two voices are not counted to the end
print("bars in each part",{n:x[0] for n,x in info.items()}); print("theme returns in the file's bars",starts)
R=starts[0]; FIRST=R-2                       # the two bars of horns before the theme
SHIFT=82                                     # file bar -> printed bar, in the first time through the second part
END=281                                      # the second part ends here; the coda is at 398 to 413
CODA=[(FIRST,END),(398,413)]
print("printed bar of the theme",R-SHIFT+1,"| length",END-FIRST+15,"bars")
if "--look" in sys.argv:
    for n in PARTS: print(n,[(round(a/4+1,2),d) for a,d in info[n][1] if a/4>=FIRST-SHIFT-8],"tremolos",len(info[n][2]))
    sys.exit()
LOUD={"pp":46,"p":62,"fp":78,"f":104,"ff":112}
SOUND=[(0,68),(0,60),(0,60),(20,48),(25,48),(30,48),(40,48),(50,48),(0,70)]  # bank and program; basses and bassoon play the cello part
VOL=[84,78,78,104,98,98,102,104,70]; PAN=[58,44,40,38,52,76,86,92,70]
random.seed(25); out=mido.MidiFile(ticks_per_beat=480); tempo=mido.MetaMessage("set_tempo",tempo=mido.bpm2tempo(BPM))
t0=mido.MidiTrack([tempo]); out.tracks.append(t0)
length=sum(b-a for a,b in CODA); rounds=[(0,CODA),(length,[(FIRST,FIRST+22)])]
for k in range(9):
    src=6 if k>=6 else k; name=PARTS[src]; _,dyn,trem=info[name]; ch=k if k<9 else k+1; ev=[]
    def level(q):
        d=[x for a,x in dyn if a<=q+.01 and x in LOUD]; return LOUD[d[-1]] if d else 104
    tset={round(a*4) for a,_ in trem}
    for off,order in rounds:
        pos=off
        for a,b in order:
            shift=SHIFT if b<=END else 199
            for s,e,p in tracks[src]:
                if not a*4<=s<b*4: continue
                q=s-shift*4; at=(s/4-a+pos)*4; n=p-12 if k==7 else p
                if k==7 and n<28: n+=12
                beat=(s%4); strong=7 if beat<.02 else 3 if abs(beat-2)<.02 else 0 if abs(s-round(s))<.02 else -5
                vel=level(q)+strong
                if k==0 and level(q)<70 or k==0 and R*4+64<=s<R*4+112: vel=84     # the oboe sings its solo over the soft strings
                pieces=[(at,e-s)]
                if round(q*4) in tset and k in(3,4,5) and e-s>.3: # a tremolo: four strokes for every quarter
                    m=max(1,round((e-s)*4)); pieces=[(at+i/4,.25) for i in range(m)]
                for i,(x,l) in enumerate(pieces):
                    short=.93 if l>.3 else .88
                    w=max(20,min(122,vel+random.randint(-3,3)-(5 if i%2 else 0)-(4 if len(pieces)>1 else 0)))
                    jit=random.uniform(-.012,.012); ev.append((max(0,x+jit),1,n,w)); ev.append((max(0,x+jit)+max(.06,l*short),0,n,0))
            pos+=b-a
    for off in(0,length): # the horns grow through the two bars before the theme
        if k in(1,2):
            for i in range(33): ev.append((off*4+i/4-.02 if i else off*4,2,11,34+round(93*i/32)))
    tr=mido.MidiTrack(); out.tracks.append(tr); B,P=SOUND[k]
    for c,val in((0,B),(32,0)): tr.append(mido.Message("control_change",channel=ch,control=c,value=val))
    tr.append(mido.Message("program_change",channel=ch,program=P))
    for c,val in((7,VOL[k]),(10,PAN[k]),(91,70)): tr.append(mido.Message("control_change",channel=ch,control=c,value=val))
    now=0
    for x,kind,n,w in sorted(ev,key=lambda e:(e[0],e[1])):
        tick=max(now,round(x*480)); d=tick-now; now=tick
        tr.append(mido.Message("control_change",channel=ch,control=n,value=w,time=d) if kind==2 else mido.Message("note_on" if kind else "note_off",channel=ch,note=n,velocity=w,time=d))
out.save("ours.mid"); print("round",round(length*4*60/BPM,1),"s, file",round(out.length,1),"s")
open("round.txt","w").write(str(length*4*60/BPM))
