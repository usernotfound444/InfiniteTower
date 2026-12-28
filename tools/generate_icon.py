"""Create the original tower icon using a pixel grid."""
from pathlib import Path
import struct,zlib
root=Path(__file__).resolve().parents[1]
out=root/"assets"
out.mkdir(exist_ok=True)
n=32
pixels=[[(31,30,53,255) for x in range(n)] for y in range(n)]
def rect(x,y,w,h,c):
    for yy in range(max(0,y),min(n,y+h)):
        for xx in range(max(0,x),min(n,x+w)): pixels[yy][xx]=(*c,255)
stone=(118,112,143); edge=(211,168,107); shadow=(64,60,91); glow=(255,220,143)
rect(8,9,16,20,shadow); rect(10,10,12,19,stone)
for y in (12,17,22,27):
    rect(8,y,16,2,edge); rect(10,y+2,12,1,shadow)
rect(7,7,18,3,edge)
for x in (8,13,18,23): rect(x,4,3,4,edge)
rect(14,15,4,5,glow); rect(14,23,4,4,glow)
rect(15,1,2,3,glow)
def chunk(t,d): return struct.pack(">I",len(d))+t+d+struct.pack(">I",zlib.crc32(t+d)&0xffffffff)
def image(size):
    raw=b"".join(b"\0"+bytes(v for x in range(size) for v in pixels[y*n//size][x*n//size]) for y in range(size))
    return b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",size,size,8,6,0,0,0))+chunk(b"IDAT",zlib.compress(raw))+chunk(b"IEND",b"")
(out/"tower.png").write_bytes(image(n))
sizes=(16,32,48,64,128,256)
images=[image(size) for size in sizes]
offset=6+16*len(sizes)
entries=[]
for size,data in zip(sizes,images):
    entries.append(struct.pack("<BBBBHHII",size%256,size%256,0,0,1,32,len(data),offset))
    offset+=len(data)
ico=struct.pack("<HHH",0,1,len(sizes))+b"".join(entries)+b"".join(images)
(out/"tower.ico").write_bytes(ico)
