# BLACK TRIANGLE SIEGE

*A fixed-gun shooter for the Amstrad CPC 464.*

<p align="center">
<img src="docs/loader.gif" width="80%" alt="The loading screen: a cannon fires a beam of fire at black triangles, cubes and tori over a burning city, a woman screams on the right, and LambdaMikel's wire-frame head materialises in the sky">
</p>

An original game: the black triangles have come through their tunnel, and
now they come out of it into the sky over the city, one by one, together
with spinning cubes and tori. They form up and march from side to side,
coming lower at every turn, and burn the city with red lasers. You have
one gun on the ground, a few shields and the odd monster bomb. Hold out
wave after wave before the city falls.
It does not reproduce any existing game's name, graphics, sound or levels.

**The Black Triangle games** for the Amstrad CPC:

1. [**BLACK TRIANGLE WAVE**](https://github.com/lambdamikel/cpc-black-triangle-wave):
   a first-person spire-field shooter, where the black triangle first appears
2. [**BLACK TRIANGLE INVASION**](https://github.com/lambdamikel/cpc-black-triangle-invasion):
   a first-person vector tunnel shooter: the triangles come down their tunnel towards Earth
3. **BLACK TRIANGLE SIEGE** (this one): they come out of the tunnel and lay siege to the city
4. [**BLACK TRIANGLE TRILOGY**](https://github.com/lambdamikel/cpc-black-triangle-trilogy):
   all three as one campaign on one disc, with a story between the games and a last stand against the MCPC

© 2026 Claude & LambdaMikel. Written in Z80 assembly by Claude (Anthropic),
in Claude Code, with LambdaMikel. The loading screen's wire-frame head is
the MCPC's head from LambdaMikel's
[*The Wrath of the MCPC*](https://github.com/lambdamikel/the-wrath-of-the-mcpc).

## Download and play

| file | what |
|---|---|
| **[siege.dsk](https://github.com/lambdamikel/cpc-black-triangle-siege/releases/download/v1.0/siege.dsk)** | the game disc (release 1.0): loader with the cover picture, and the game. The latest build is [dsk/siege.dsk](dsk/siege.dsk) |

Put it in drive A of a CPC 464 with a disc drive (DDI-1), a 664 or a 6128,
or any CPC emulator, or a Gotek, and type

    RUN"SIEGE

`RUN"SIEGE` starts the loader (SIEGE.BIN): it fades in the cover picture
(SIEGE.SCR), switches on the triangles' lights, sets the lasers pulsing,
lets the MCPC's head materialise in the sky and loads the game
(SIEGE.GAM).
`RUN"SIEGE.GAM` starts the game without the picture.

Runs on a plain CPC 464 64K (and 664/6128). Classic CRTC types 0/1/2 only;
no Plus features, no RAM expansion needed. There is no tape version.

In MAME:

    mame cpc464 -exp ddi1 -flop siege.dsk -autoboot_delay 3 -autoboot_command 'run"siege\n'

## Screenshots

| | |
|---|---|
| <img src="docs/title.png" alt="Title screen"><br>The title screen, with its own march; left and right pick the level | <img src="docs/tunnel.png" alt="A triangle coming out of the tunnel"><br>A black triangle comes out of the tunnel: while it is still in the tunnel's mouth, shots can't touch it |
| <img src="docs/shielded.png" alt="A shielded triangle"><br>A triangle with its shield up: cyan, and immune for a second or two | <img src="docs/hit.png" alt="A cube blown apart, a laser burning the city"><br>A cube blown apart, while a triangle's laser burns into the city |
| <img src="docs/formation.png" alt="A full formation"><br>Eight of them in formation, two lasers at once, half the city gone | <img src="docs/shield.png" alt="The gun's shield"><br>UP raises the gun's shield: a dome that stops the lasers for three seconds |
| <img src="docs/bomb.png" alt="Monster bomb"><br>DOWN fires a MONSTER BOMB: a flash, and every enemy out of the tunnel is gone | <img src="docs/gameover.png" alt="Game over"><br>GAME OVER: the last gun is lost and the city is down to 15% |

All taken in MAME (CPC 464 with DDI-1), every scanline doubled.

## Controls

Joystick, or cursor keys + SPACE or COPY.

* Left/right: move the gun. Fire: shoot (two shots in the air at a time).
* Up: shield. Down: monster bomb.
* On the title screen left/right pick the level (EASY, NORMAL, HARD) and
  fire starts a game.

## Game

* The enemies come out of the tunnel at the top one at a time and fly to
  their places in the formation, at most 8 on the screen. While they are
  coming out, and while they are still in the tunnel's mouth, shots can't
  hurt them.
* The formation marches from side to side and drops a little at each
  turn. The lower it gets and the fewer are left, the faster it goes, and
  its march (the low pulse you hear) gets higher and quicker.
* In formation they charge up and fire red lasers straight down. A laser
  burns the city away from the top, and a laser that meets the gun costs a
  life. There are 3 guns.
* A triangle takes 2 hits, a cube or a torus 1. Now and then a triangle
  raises its shield: it turns cyan for one or two seconds and shots
  bounce off it.
* CITY is how much of the city is left. At 0% (when 60% of the skyline has
  burned) the city has fallen and the game is over.
* Each wave brings 6 + twice the wave number of enemies (at most 20), a
  faster formation, quicker arrivals and more lasers at a time (up to 3),
  in new colours. A cleared wave gives 10 points for each percent of the
  city left.
* Shield (UP): a dome over the gun stops the lasers for three seconds; it
  blinks before it goes. 5, 4 or 3 shields a game, by level (the panel's
  first counter).
* Monster bomb (DOWN): destroys every enemy that is out of the tunnel,
  with a white flash. One to start with, another for every 12 enemies you
  shoot, at most 3 (the panel's second counter).
* Levels: EASY starts with wave 1, NORMAL one wave on, HARD three waves
  on. The harder the level, the faster lasers burn the city, the fewer
  shields and the more often triangles raise theirs.
* Scores: triangle 300, torus 150, cube 100.

## How it works (short)

* Screen: mode 0, 160×200 (the standard size): the panel at the top,
  the sky, and the city in the bottom 40 lines. Double buffered at #8000
  and #C000; the 300 Hz interrupt flips R12 during VSYNC, animates the
  inks (the burning city, the bomb's flash) and plays the sound.
* Only what moves is redrawn: everything drawn into the sky registers its
  box, and when that page comes round again those boxes are cleared back to
  the sky. The city is in both pages and never cleared.
* A laser eats the city from the top: the top pixel of its column turns
  into sky and the one under it starts to burn (a pen the interrupt
  cycles). A height map per column says where the buildings begin; the
  CITY percentage counts the pixels burned.
* Cubes and tori are wireframes from tables of their vertices for 32 steps
  of their spin, drawn with unrolled Bresenham line chains
  (`tools/mklines.py`); the triangles are filled black with scanline spans.
  Everything grows out of the small vector tunnel at the top.
* One game step per 50 Hz frame that passed since the last picture (at
  most 4), so the game keeps its speed when the picture rate drops: about
  9 frames per second with a full formation, 15 to 20 with a few enemies,
  measured in MAME.
* The loader works as in the sister games: firmware calls, the picture
  loaded straight into the screen with all inks black, faded in one RGB
  channel at a time, the triangles' lights switched on, the lasers set
  pulsing, then the MCPC's wire-frame head materialises in the sky, one
  segment and its mirror image per frame, plotted only over the sky's
  inks.
* The cover picture is generated by `tools/mkcover.py`: the sky, city,
  tunnel, enemies, the cannon and its beam of fire from geometry and
  shading, the woman from shapes and shading, her face drawn pixel by
  pixel.
* AY: an effects driver with per-channel sweeps and priorities (shots,
  lasers, explosions, the shield, the bomb, the shield's "tink"), the
  formation's march on channel C, and a three-voice title tune, a march in
  E minor.

## Building

Needs [RASM](https://github.com/EdouardBERGE/rasm),
[iDSK](https://github.com/cpcsdk/idsk) and Python 3 with numpy and Pillow;
the test tools also need MAME with the `cpc464`, `cpc6128` and `cpc_ddi1`
ROM sets, and `xvfb-run`. Say where they are in the environment or in
`tools/config.local.sh` (not in git), for example

    RASM=$HOME/cpc/rasm/rasm
    IDSK=$HOME/cpc/idsk/iDSK
    CPC_ROMS=$HOME/cpc/mame-roms

and run

    tools/build.sh                 # -> dsk/siege.dsk

`src/tables.inc`, `src/lines.inc`, `src/city.inc` and `src/cover.inc` are
generated by the build (they are in git too, so the game assembles with
RASM alone).

`-DCAMPAIGN=1` builds the game for
[BLACK TRIANGLE TRILOGY](https://github.com/lambdamikel/cpc-black-triangle-trilogy)
(`src/camp.asm`): the trilogy's `tools/build.sh` does that, with the
trilogy's `src/` on the include path. The normal build doesn't change.

## Tools

| | |
|---|---|
| `tools/mktables.py` | generates `src/tables.inc` (screen addresses, multiplication tables, the font, the shapes, the tunnel's rings, the gun and its shield dome, the title tune) |
| `tools/mklines.py` | generates `src/lines.inc` (the unrolled line chains) |
| `tools/mkcity.py` | generates `src/city.inc` (the skyline) and `build/city.png` |
| `tools/mkcover.py` | draws the cover picture: `build/cover.scr` (screen memory), `src/cover.inc` (palette, fade and the head's segments for the loader), `build/cover.png` (preview with the finished head), `build/cover-done.scr` (that screen as bytes) |
| `tools/mcpchead.txt` | the MCPC's head as polylines (from *The Wrath of the MCPC*) |
| `tools/build.sh` | tables, line chains, city, cover, RASM (game and loader), AMSDOS headers, disc image |
| `tools/run.sh dir [cpc464]` | headless MAME run: `S_KEYS="from-to:key,..."` (CPC key numbers), `S_EVERY` snapshots, `S_POKE="frame:SYMBOL+off=value"`, `S_AUTO` a test autopilot, `S_WATCH` logs bytes, prints fps; `S_DUMP="addr,len,file,frame,..."` RAM dumps. The tools type `RUN"SIEGE.GAM` (no loader); `S_RUN='RUN"SIEGE'` runs the loader |
| `tools/crash.lua` | stops at the first stray write to #0000-#00FF or into the tables, or execution outside the code |
| `tools/bench.sh a=SYM,b=SYM` | time between marker addresses (MAME read taps) and calls per frame |

`FPSON equ 1` in `src/siege.asm` shows frames per second in the panel.

## Licence

GPL-3.0, see [LICENSE](LICENSE).
