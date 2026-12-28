"""Generate original, deterministic PCM effects and environmental ambience."""
from pathlib import Path
import math, random, wave, struct
ROOT=Path(__file__).resolve().parents[1]/"audio"
ROOT.mkdir(exist_ok=True)
RATE=22050
TAU=2*math.pi
def write(name, seconds, synth):
    n=int(RATE*seconds)
    data=bytearray()
    for i in range(n):
        v=max(-0.95,min(0.95,synth(i/RATE,i/n)))
        data.extend(struct.pack("<h",int(v*32767)))
    with wave.open(str(ROOT/(name+".wav")),"wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE); f.writeframes(data)
def effect(name,dur,lo,hi,shape=0):
    def sample(t,u):
        phase=TAU*(lo*t+(hi-lo)*t*t/(2*dur))
        tone=math.sin(phase) if shape==0 else (1 if math.sin(phase)>0 else -1)*0.65
        env=min(1,u*24)*max(0,1-u)**1.6
        return tone*env*0.23
    write(name,dur,sample)
for args in [
    ("jump",.19,240,620,1),("wall",.22,320,730,1),
    ("dash",.22,760,135,1),("land",.10,120,65,0),
    ("coin",.17,850,1400,0),("relic",.42,480,960,0),
    ("hit",.24,220,58,1),("heal",.30,410,800,0),
    ("menu_sfx",.09,420,550,0),("warning",.35,180,310,1),
    ("guardian_sfx",.55,120,240,1),("death",.65,320,45,1),
    ("platform",.15,160,210,0)]:
    effect(*args)
for biome in range(6):
    rng=random.Random(200+biome)
    state=[0.0]
    freq=[49,73,92,110,65,138][biome]
    def ambience(t,u):
        state[0]=state[0]*.985+rng.uniform(-1,1)*.015
        fade=min(1,u*20,(1-u)*20)
        wind=state[0]*(.6+.25*math.sin(TAU*t*.5))
        hum=.018*math.sin(TAU*freq*t)*(.6+.4*math.sin(TAU*t*.25))
        return (wind+hum)*fade
    write("ambience_"+str(biome),8,ambience)
print("Generated original effects and six ambience loops")
