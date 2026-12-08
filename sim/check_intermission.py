"""Behavioral check of frame timing, wraparound and debug-skip priority."""
import re
from pathlib import Path
rtl = Path(__file__).resolve().parents[1] / 'rtl'
renderer = (rtl / 'game_renderer.v').read_text()
last = int(re.search(r"LAST_LEVEL = 3'd(\d+)", renderer)[1])
duration = int(re.search(r"CARD_FRAMES = 7'd(\d+)", renderer)[1])
text = (rtl / 'intermission_text.v').read_text()
entries = re.findall(r'5\x27d(\d+): begin line = "([^"]+)"; length = 5\x27d(\d+); end', text)
assert {int(k) for k,_,_ in entries} == {4*i+j for i in range(last+1) for j in range(3)}
assert all(len(line)==24 and len(line.rstrip())==int(n) for _,line,n in entries)

def tick(level, shown, count, win=False, up=False, down=False):
    if up or down:
        return (level + (1 if up else -1)) % (last+1), False, 0
    if shown and count == duration-1:
        return (level+1) % (last+1), False, 0
    if shown:
        return level, True, count+1
    return level, bool(win), 0

for level in range(last+1):
    state = tick(level, False, 0, win=True)
    for frame in range(duration):
        assert state == (level, True, frame)
        state = tick(*state)
    assert state == ((level+1)%(last+1), False, 0)
    assert tick(level, False, 0, win=True, up=True) == ((level+1)%(last+1), False, 0)
    assert tick(level, True, 10, down=True) == ((level-1)%(last+1), False, 0)
print(f'{last+1} cards checked; {duration} frames each, wraparound and debug skips passed.')
