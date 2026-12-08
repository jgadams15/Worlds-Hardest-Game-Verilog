import re
from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=root/'rtl'
s=(p/'level_settings.v').read_text()
m=re.findall(r'line\s*=\s*"([.FSCE]{20})"',(p/'level_rom.v').read_text().split("else if(level == 3'd5)")[1].split('endcase')[0])[:15]
def tile(x,y): return m[y//8][x//8] if 0<=x<160 and 0<=y<120 else '.'
def wall(x,y):
 return tile(x,y)=='.' and any((x%8==a if dx else y%8==a) and tile(x+dx,y+dy)!='.' for a,dx,dy in [(0,-1,0),(7,1,0),(0,0,-1),(7,0,1)])
w={(x,y) for x in range(160) for y in range(120) if wall(x,y)}
renderer = (root / 'rtl/game_renderer.v').read_text()
def loop_field(name):
    row = next(line for line in renderer.splitlines() if f' LOOP_{name} = ' in line)
    repeat = re.search(r"\{(\d+)\{8'd(\d+)\}\}", row)
    if repeat:
        return (int(repeat[2]),) * int(repeat[1])
    return tuple(map(int,re.findall(r"8'd(\d+)",row)))[::-1]
loops = list(zip(loop_field('X'),loop_field('Y'),loop_field('PHASE'),strict=True))
LOOPS = [(x,y,8,8,phase) for x,y,phase in loops]
def danger():
 blocked=set(); left=set();right=set();above=set();below=set()
 points=[]
 for x,y,w,h,phase in LOOPS:
  k=(phase+(t+1)//2)%(2*(w+h))
  if k<w: points.append((x+k,y))
  elif k<w+h: points.append((x+w,y+k-w))
  elif k<2*w+h: points.append((x+2*w+h-k,y+h))
  else: points.append((x,y+2*(w+h)-k))
 for x,y in points:
  blocked.update((a,b) for a in range(x-6,x+5) for b in range(y-6,y+5))
  left.update((a,b) for a in range(x+4,x+5+1) for b in range(y-5,y+4))
  right.update((a,b) for a in range(x-6-1,x-5) for b in range(y-5,y+4))
  above.update((a,b) for a in range(x-5,x+4) for b in range(y+4,y+5+1))
  below.update((a,b) for a in range(x-5,x+4) for b in range(y-6-1,y-5))
 return blocked | (left & right) | (above & below)

from functools import lru_cache
@lru_cache(None)
def moves(x,y):
 xs=[0]; ys=[0]
 if x and not any((x-1,b) in w for b in range(y,y+6)): xs.append(-1)
 if x<154 and not any((x+6,b) in w for b in range(y,y+6)): xs.append(1)
 if y and not any((a,y-1) in w for a in range(x,x+6)): ys.append(-1)
 if y<114 and not any((a,y+6) in w for a in range(x,x+6)): ys.append(1)
 return [(x+dx,y+dy) for dx in xs for dy in ys]
# Search cardinal movement only: conservative, no corner cutting or checkpoint deaths.
start=(13,29,False); frontier={start}; history=[]
cx,cy=(int(re.search(rf"L_C0_{axis} = mixed_patrols \? 8'd(\d+)",s)[1]) for axis in ('X','Y'))
coin_size = int(re.search(r'coin #\(\.SIZE\((\d+)\)\) c0',(p/'coin_layer.v').read_text())[1])
assert "L_C_ON = mixed_patrols ? 4'b0001" in s
finish={(x,y) for x in range(155) for y in range(115) if any(tile(a,b)=='E' for a in (x,x+5) for b in (y,y+5))}
for t in range(1,3001):
 d=danger(); nxt={}
 for x,y,grabbed in frontier:
  for u,v in moves(x,y):
   if (u==x or v==y) and (u,v) not in d: nxt[(u,v,grabbed or (u<cx+coin_size and cx<u+6 and v<cy+coin_size and cy<v+6))]=(x,y,grabbed)
 history.append(nxt)
 frontier=set(nxt)
 found={q for q in frontier if q[2] and q[:2] in finish}
 if found:
  end=min(found); q=end; path=[q]
  for h in reversed(history): q=h[q]; path.append(q)
  path.reverse()
  from itertools import groupby
  seq=[(b[0]-a[0],b[1]-a[1]) for a,b in zip(path,path[1:])]
  print('FINISH',t,end,'checkpoint',any(tile(x+3,y+3)=='C' for x,y,_ in path))
  print('Coin collected at tick',next(i for i,q in enumerate(path) if q[2]))
  print([(d,len(list(g))) for d,g in groupby(seq)])
  break
else: print('NO ROUTE within 3000 ticks',len(frontier))
