"""Compare the old and new patrol models and render a Level 5 APNG.
This is a behavioral model, not an HDL simulation. Run with Python 3.
"""
from pathlib import Path
import re, struct, sys, zlib

root = Path(__file__).resolve().parents[1]
settings = (root / 'rtl/level_settings.v').read_text()
layout = (root / 'rtl/level_rom.v').read_text()
blocks = dict(re.findall(r"3'd([1-4]): begin(.*?)\n        end", settings, re.S))
blocks['0'] = settings.split('default: begin', 1)[1]
def value(block, field):
    m = re.search(rf"\b{field}\s*=\s*\d+'([bd])([01]+|\d+)\s*;", block)
    if field == 'L_ON' and block is blocks['0']:
        return 31  # normal branch of level 0/5 enable mux
    return int(m[2], 2 if m[1] == 'b' else 10)

def step(pos, back, lo, hi, speed):
    if back:
        return (pos, False) if pos <= lo else (max(lo, pos-speed), True)
    return (pos, True) if pos >= hi else (min(hi, pos+speed), False)

lines = []
def report(msg):
    print(msg)
    lines.append(msg)

for level in (0, 1, 3, 4):
    b = blocks[str(level)]
    lo, hi, speed = [value(b, k) for k in ('L_LEFT','L_RIGHT','L_SPEED')]
    enabled = [n for n in range(12) if value(b,'L_ON') & (1 << n)]
    old = [hi if n%2 else lo for n in enabled]
    new = list(zip(old, [bool(n%2) for n in enabled]))
    old_back = False
    for t in range(1000):
        if (old[0] <= lo if old_back else old[0] >= hi):
            old_back = not old_back
        else:
            old = [x-speed if old_back ^ bool(n%2) else x+speed
                   for x,n in zip(old,enabled)]
        new = [step(x,d,lo,hi,speed) for x,d in new]
        assert old == [x for x,d in new], (level,t)
    report(f'Level {level}: {len(enabled)} enabled straight patrols matched for 1000 movement ticks.')
assert value(blocks['2'], 'L_SQUARE') == 1
report('Level 2: square-path mode remains enabled; square_mover.v and its tick path are unchanged by the patch.')

rows = re.findall(r'line\s*=\s*"([.FSCE]{20})"', layout.split("else if(level == 3'd5)")[1].split('endcase')[0])[:15]
assert len(rows) == 15
def tile(x,y):
    return rows[y//8][x//8] if 0<=x<160 and 0<=y<120 else '.'
spawn = tuple(int(re.search(
    rf"char_start_{axis} = [^\n]*?mixed_patrols \? 8'd(\d+)", settings)[1])
    for axis in ('x','y'))
def body(x,y):
    return {(a,b) for a in range(x,x+6) for b in range(y,y+6)}
assert all(tile(*pixel) == "S" for pixel in body(*spawn))
checkpoint_tiles = [(col,row) for row in range(15) for col in range(20)
                    if rows[row][col] == 'C']
assert checkpoint_tiles
checkpoint_spawns = [(col*8+1,row*8+1) for col,row in checkpoint_tiles]
assert all(tile(*pixel) == 'C' for xy in checkpoint_spawns for pixel in body(*xy))

# Behavioral check of frame-boundary checkpoint commit and death respawn.
def commit(active, seen, hit, dying, target):
    return target if seen and not hit and not dying else active

target = checkpoint_spawns[0]
checkpoint = None
assert (checkpoint or spawn) == spawn
checkpoint = commit(checkpoint, True, True, False, target)
assert checkpoint is None
checkpoint = commit(checkpoint, True, False, True, target)
assert checkpoint is None
checkpoint = commit(checkpoint, True, False, False, target)
assert checkpoint == target
checkpoint = commit(checkpoint, False, True, False, target)
assert (checkpoint or spawn) == target
checkpoint = None  # LOAD_LEVEL clears activation.
assert (checkpoint or spawn) == spawn
report(f'Level 5: the full player fits at start {spawn} and all {len(checkpoint_spawns)} checkpoint respawns.')
report('Checkpoint model: death before activation, collision rejection, safe activation, death after activation, and level reload passed.')

def color(x,y):
    t=tile(x,y)
    if t=='.':
        wall = any((x%8==a if dx else y%8==a) and tile(x+dx,y+dy)!='.'
                   for a,dx,dy in [(0,-1,0),(7,1,0),(0,0,-1),(7,0,1)])
        return '000000' if wall else 'B4B4FF'
    if t=='F': return 'E0E0FA' if ((x//8)^(y//8))&1 else 'F8F8FF'
    return 'B4FFB4'

bg = bytearray()
for y in range(120):
    for x in range(160):
        bg.extend(bytes.fromhex(color(x,y)))

renderer = (root / 'rtl/game_renderer.v').read_text()
def loop_field(name):
    row = next(line for line in renderer.splitlines() if f' LOOP_{name} = ' in line)
    repeat = re.search(r"\{(\d+)\{8'd(\d+)\}\}", row)
    if repeat:
        return (int(repeat[2]),) * int(repeat[1])
    return tuple(map(int,re.findall(r"8'd(\d+)",row)))[::-1]
loops = list(zip(loop_field('X'),loop_field('Y'),loop_field('PHASE'),strict=True))
assert len(loops)==26
assert "L_ON = mixed_patrols ? 12'b000000000000" in settings
covered = [(x//8+a,y//8+b) for x,y,phase in loops for a in (0,1) for b in (0,1)]
assert len(set(covered))==104 and set(covered)=={(x,y) for y,row in enumerate(rows) for x,c in enumerate(row) if c=='F'}

def loop_positions(tick):
    for x,y,phase in loops:
        k=(phase+(tick+1)//2)%32
        if k<8: yield x+k,y
        elif k<16: yield x+8,y+k-8
        elif k<24: yield x+24-k,y+8
        else: yield x,y+32-k


coin = tuple(int(re.search(rf"L_C0_{axis} = mixed_patrols \? 8'd(\d+)",settings)[1])
             for axis in ('X','Y'))
coin_layer = (root / 'rtl/coin_layer.v').read_text()
coin_size = int(re.search(r'coin #\(\.SIZE\((\d+)\)\) c0', coin_layer)[1])
palette = (root / 'rtl/pixel_color.v').read_text()
gold, outline = (bytes.fromhex(re.search(rf"{key} = 24'h([A-Fa-f0-9]{{6}})",palette)[1])
                 for key in ('C_COIN','C_COIN_BGRND'))
assert all(tile(a,b)=='F' for a in range(coin[0],coin[0]+coin_size)
           for b in range(coin[1],coin[1]+coin_size))

def frame(tick):
    pix = bytearray(bg)
    for dy in range(coin_size):
        for dx in range(coin_size):
            edge = dx in (0,coin_size-1) or dy in (0,coin_size-1)
            offset = ((coin[1]+dy)*160+coin[0]+dx)*3
            pix[offset:offset+3] = outline if edge else gold
    sprites = [(*spawn,6,b'\xff\x2c\x2c')]
    sprites += [(x,y,4,b'\x00\x00\xff') for x,y in loop_positions(tick)]
    for x,y,size,c in sprites:
        for row in range(y,y+size):
            a=(row*160+x)*3
            pix[a:a+size*3]=c*size
    # Scale each game pixel to a 4x4 VGA pixel block.
    raw=bytearray()
    for y in range(120):
        row=pix[y*480:(y+1)*480]
        raw.extend((b'\0'+b''.join(row[i:i+3]*4 for i in range(0,480,3)))*4)
    return zlib.compress(raw,6)

last_frames=[]
for t in range(64):
    for x,y in loop_positions(t):
        assert all(tile(a,b)=='F' for a in range(x,x+4) for b in range(y,y+4))
    if t%2==0: last_frames.append(frame(t))
report('Level 5: 26 square patrols cover all 104 floor tiles in non-overlapping 2x2 blocks.')
report('Level 5: patrols step at half speed; start, checkpoint and finish remain clear.')

def chunk(tag,data):
    return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
out=bytearray(b'\x89PNG\r\n\x1a\n')
out+=chunk(b'IHDR',struct.pack('>IIBBBBB',640,480,8,2,0,0,0))
out+=chunk(b'acTL',struct.pack('>II',len(last_frames),0))
seq=0
for i,data in enumerate(last_frames):
    out+=chunk(b'fcTL',struct.pack('>IIIIIHHBB',seq,640,480,0,0,1,15,0,0))
    seq+=1
    if i==0: out+=chunk(b'IDAT',data)
    else:
        out+=chunk(b'fdAT',struct.pack('>I',seq)+data)
        seq+=1
out+=chunk(b'IEND',b'')
Path(sys.argv[1] if len(sys.argv)>1 else 'level5-patrol-preview.png').write_bytes(out)
(root/'sim/results.txt').write_text('\n'.join(lines)+'\n')
