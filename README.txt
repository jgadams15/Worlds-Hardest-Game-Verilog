Worlds Hardest Game FPGA - independent patrols
Open vga_driver_to_frame_buf.qpf in Quartus. Recompile before programming.
Changed RTL: enemy_unit.v, game_renderer.v, level_settings.v.
Levels 0-4 retain original maps, bounds, speeds, lanes, enable masks and square
paths. Level 5 uses ten vertical patrols.
No existing bitstream is included; this is an updated source project.

Behavioral verification: run python3 sim/check_patrols.py from this directory.
It compares old and new straight patrol equations, checks the new patrols fit
the map, and writes an animated PNG. Open the PNG in an APNG-capable browser.
It is not an HDL simulator run or a Quartus compilation.

Level 5 start: game pixel (13,29), inside the upper-left green start zone.
The full player fits without overlapping any patrol. Touch a green
checkpoint tile with the player center and complete a collision-free frame
to activate it. A death returns to the start until activation, then to the
activated tile after the existing fade. Level load clears activation and
death still clears all collected coins. Level 5 requires one bottom-right coin at (142,94).

Level 5 patrols: one half-speed square patrol per 2x2 floor block (26
total). Start, checkpoint and finish are excluded. All previous level 5
patrols were removed. Run sim/find_no_squeeze_route.py for the route check.

The 26 patrols move in unison, starting halfway along the top edge of
each square. The route check requires a one-game-pixel buffer from enemies.

Level 6 is the 16x10 box, with 2x2 start, checkpoint, and finish.
Fourteen random_walk_enemy instances move a pixel per movement tick
and choose a direction every six ticks. Their full sprites stay out
of all green zones. Level 5 advances to level 6, which wraps to level 0.
Run python3 sim/check_box_level.py to reproduce the behavioral replay.

Intermission: normal wins display an original card for 90 video frames.
Level 6 displays the clear card before wrapping to level 0. Debug level
skips bypass the card. Counters remain intact; gameplay pauses on cards.
