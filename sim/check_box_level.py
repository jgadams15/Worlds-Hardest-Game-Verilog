from pathlib import Path
import struct as s,zlib as z,heapq,itertools,re,sys
root=Path(__file__).resolve().parents[1]
p=(root/'sim/box_level_base.png').read_bytes()
def c(k,d):return s.pack('>I',len(d))+k+d+s.pack('>I',z.crc32(k+d))
i=8; data=[]
while i<len(p):
 n,k=s.unpack_from('>I4s',p,i)
 if k==b'IDAT':data.append(p[i+8:i+8+n])
 i+=n+12
base=z.decompress(b''.join(data))
safe=[(16,16,32,32),(72,48,88,64),(128,80,144,96)]
renderer=(root/'rtl/game_renderer.v').read_text()
def packed(name, pattern, radix):
 row=next(line for line in renderer.splitlines() if f' {name} = ' in line)
 return [int(v,radix) for v in re.findall(pattern,row)][::-1]
actors=[[x,y,seed,0] for x,y,seed in zip(packed('WALK_X',r"8'd(\d+)",10),
          packed('WALK_Y',r"8'd(\d+)",10),packed('WALK_SEEDS',r"16'h([A-Fa-f0-9]+)",16),strict=True)]
cadence=int(re.search(r"WALK_RESELECT_TICKS = 3'd(\d+)",renderer)[1])
assert len(actors)==14 and cadence==6

dirs=((1,0),(-1,0),(0,1),(0,-1),(0,0))
positions=[];blocked=[]
for t in range(401):
 snapshot=[(x,y) for x,y,_,_ in actors];positions.append(snapshot)
 for x,y in snapshot:
  assert 16<=x<=140 and 16<=y<=92
  assert not any(x<a2 and x+4>a and y<b2 and y+4>b for a,b,a2,b2 in safe)
 blocked.append({(u,v) for x,y in snapshot for u in range(x-6,x+5) for v in range(y-6,y+5)})
 for q in actors:
  x,y,l,d=q
  if t%cadence==0:l=(l>>1)^(0xB400 if l&1 else 0);d=l&3
  dx,dy=dirs[d];u,v=x+dx,y+dy
  if 16<=u<=140 and 16<=v<=92 and not any(u<a2 and u+4>a and v<b2 and v+4>b for a,b,a2,b2 in safe):x,y=u,v
  q[:]=x,y,l,d
def heuristic(x,y,cp):return (max(123-x,0)+max(75-y,0)) if cp else abs(x-69)+abs(y-45)+84
start=(21,21,0,False,4)
serial=itertools.count();heap=[(0,0,next(serial),start)];dist={start:0};prev={}
while heap:
 _,cost,_,q=heapq.heappop(heap)
 if cost!=dist[q]:continue
 x,y,t,cp,last=q
 if cp and x+6>128 and y+6>80:
  path=[q]
  while q!=start:q=prev[q];path.append(q)
  path.reverse();break
 if t==400:continue
 for d,(dx,dy) in enumerate(dirs):
  u,v=x+dx,y+dy
  if not(16<=u<=138 and 16<=v<=90) or (u,v) in blocked[t+1]:continue
  got=cp or (72<=u+3<88 and 48<=v+3<64)
  k=(u,v,t+1,got,d);score=cost+1+10*(d!=last)
  if score<dist.get(k,10**9):
   dist[k]=score;prev[k]=q;heapq.heappush(heap,(score+heuristic(u,v,got),score,next(serial),k))
else:raise SystemExit('No path')
print('finish',len(path)-1,'checkpoint',next(t for _,_,t,cp,_ in path if cp),'holds',[(d,len(list(g))) for d,g in itertools.groupby(q[-1] for q in path[1:])])
# Repaint player spawn to the underlying green floor before animating it.
base=bytearray(base)
for row in range(84,108):
 a=row*1921+1+84*3;base[a:a+72]=bytes.fromhex('B4FFB4')*24
frames=[]
for x,y,t,_,_ in path:
 raw=bytearray(base)
 for a,b,size,col in [(a,b,4,'0000FF') for a,b in positions[t]]+[(x,y,6,'FF2C2C')]:
  for row in range(4*b,4*(b+size)):
   offset=row*1921+1+12*a;raw[offset:offset+12*size]=bytes.fromhex(col)*4*size
 frames.append(z.compress(raw))
out=bytearray(p[:8]+p[8:33]+c(b'acTL',s.pack('>II',len(frames),0)))
seq=0
for i,f in enumerate(frames):
 out+=c(b'fcTL',s.pack('>IIIIIHHBB',seq,640,480,0,0,35 if i==len(frames)-1 else 1,30,0,0));seq+=1
 if i==0:out+=c(b'IDAT',f)
 else:out+=c(b'fdAT',s.pack('>I',seq)+f);seq+=1
out+=c(b'IEND',b'')
Path(sys.argv[1] if len(sys.argv)>1 else 'level6-completion.png').write_bytes(out)
