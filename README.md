# 🟡 TI-Man 👻

**One maze. Four ghosts. Twelve versions.**

TI-Man is a free and open-source clone of the 1980 arcade classic Pac-Man. It
started on a TI-99/4A home computer and was then vibe coded again and again, in
one language after another, as a proof of concept: from turn-based TI BASIC to
native Windows graphics in x86-64 assembly.

![TI-Man gameplay screenshot](img/ti-man.png)

## Pick your version

### 🕹️ On the TI-99/4A

| Language | What you get | Source |
| --- | --- | --- |
| TI BASIC | Turn-based, with nothing but the built-in language | [timan.bas](src/timan.bas) |
| TI Extended BASIC | Real-time, with sprites | [timan.xb](src/timan.xb) |
| TMS9900 assembly | Real-time, with hardware sprites, joystick and sound | [timan.a99](src/timan.a99) |

All three are built and started [the same way](#build-and-run).

### 💻 On everything else

| Language | Where it runs | Source |
| --- | --- | --- |
| [C#](#windows-c) | Windows | [timan.cs](src/timan.cs) |
| [VB.NET](#windows-vbnet) | Windows | [timan-vbnet.vb](src/timan-vbnet.vb) |
| [Visual Basic 6](#windows-visual-basic-6) | Windows | [timan-vb6.frm](src/timan-vb6.frm) |
| [x86-64 assembly](#windows-x86-64-assembly) | Windows | [timan.asm](src/timan.asm) |
| [VBScript](#windows-vbscript) | Windows, as an HTML Application | [timan.hta](src/timan.hta) |
| [Python](#python-pygame) | Windows, macOS and Linux, with Pygame | [timan.py](src/timan.py) |
| [JavaScript](#web-browser-javascript) | Any modern web browser | [timan.html](src/timan.html) |
| [Java](#java) | Windows, macOS and Linux, in its own window | [timan.java](src/timan.java) |
| [PHP](#php-terminal) | A terminal | [timan.php](src/timan.php) |

## Build and run

Run the scripts from PowerShell in the project folder. The `build-*.ps1` scripts
only build, and the `run-*.ps1` scripts only start what is already built. To
build every version at once:

```powershell
.\scripts\build-all.ps1
```

It carries on if one version fails, for example because its compiler is not
installed, and ends with a summary. The Python, JavaScript, VBScript, and PHP
versions have nothing to build.

For the TI-99/4A, this builds the three versions, then copies them to
Classic99's DSK2 folder and launches Classic99:

```powershell
# PowerShell
.\scripts\build-ti.ps1
.\scripts\run-ti.ps1

# TI-99/4A

# Assembly
# Cartridge -> Apps -> Editor/Assembler
# Options -> CPU Throttling -> Normal
# Press any key to begin
# 2 for Editor/Assembler
# 5 Run program file
DSK2.TIMAN_A99

# TI Extended BASIC
# Cartridge -> Apps -> Extended BASIC
# Options -> CPU Throttling -> System Maximum
# Press any key to begin
# 2 for TI Extended BASIC
OLD DSK2.TIMAN_XB
RUN

# TI BASIC
# Options -> CPU Throttling -> System Maximum
# Press any key to begin
# 1 for TI BASIC
OLD DSK2.TIMAN_BAS
RUN
```

## Controls

| Key | Action |
| --- | --- |
| W, A, S, D or Joystick 2 | Move |
| N | New game |
| Q | Quit |

`build-ti.ps1` requires Python and xdt99 (`xas99.py`, `xbas99.py`, and `xdm99.py`).
It looks for xdt99 in `C:\xdt99` by default; use `-Xdt99Path` if it is
installed elsewhere. Build artifacts are staged under `build\`:

- Assembly: `timan_a99.img`, `timan_a99.tfi`, and `timan_a99.dsk`
- BASIC: `timan_bas.tfi` and `timan_bas.dsk`
- Extended BASIC: `timan_xb.tfi` and `timan_xb.dsk`

`run-ti.ps1` copies the `TIMAN_A99`, `TIMAN_BAS`, and `TIMAN_XB` program files to
`C:\classic99\DSK2\`. Their disk images `timan_a99.dsk`, `timan_bas.dsk`,
and `timan_xb.dsk` go to `C:\classic99\`. Existing
unrelated DSK2 files are left untouched. Use `-FiadDirectory` to choose
another folder for the programs or `-OutputDirectory` for the disk images.

In Classic99, configure DSK2 as **Files (FIAD)** pointing to
`C:\classic99\DSK2`.
The local `conf\classic99.ini` is optional emulator configuration and is not
needed by TI-Man or its scripts. `conf\classic99.ini.example` contains a
portable DSK2 FIAD example; its relative `.\DSK2\` path resolves from
Classic99's working directory.

### Windows (C#)

```powershell
.\scripts\build-cs.ps1
.\scripts\run-cs.ps1
```

This compiles `src\timan.cs` to `build\timan_cs.exe` and starts it. It uses
the C# compiler that comes with the .NET Framework 4.x on Windows, so no SDK,
Visual Studio, Python, or emulator is needed. On Windows, the arrow keys also move, Esc also quits, any connected
game controller (D-pad or stick) works, and its first button starts a new game
after Game Over.

### Python (Pygame)

```powershell
python -m pip install pygame
.\scripts\run-py.ps1
```

`src\timan.py` needs Python 3 and Pygame 2, and runs on Windows, macOS, and
Linux; outside PowerShell, run `python3 src/timan.py`. It has the same
controls as the Windows version.

### Windows (x86-64 assembly)

```powershell
.\scripts\build-asm.ps1
.\scripts\run-asm.ps1
```

This assembles `src\timan.asm` with NASM, links it with MinGW-w64 `gcc`
into `build\timan_asm.exe`, and starts it. Both tools come with WinLibs
(`winget install BrechtSanders.WinLibs.POSIX.UCRT`); pass `-Nasm` or `-Gcc` to
`build-asm.ps1` if they are not on the `PATH`. It has the same controls as
the Windows version.

### Web browser (JavaScript)

```powershell
.\scripts\run-js.ps1
```

This opens `src\timan.html` in the default browser; opening that file directly
works too, on any system. There is nothing to build or install. Press any key,
click, or press a controller's first button to start. The controls are the same
as the Windows version, except that Q (or Esc) ends the game and returns to the
start screen, because a web page cannot close its own tab.

### Java

```powershell
.\scripts\build-java.ps1
.\scripts\run-java.ps1
```

This compiles `src\timan.java` with the JDK into `build\timan_java.jar` and
starts it. Building needs a JDK, version 11 or later, found through `JAVA_HOME`
or the `java` on the `PATH`. On any system, `java src/timan.java` also runs it straight from the source. The
controls are the same as the Windows version, without game controller support.

### Windows (VB.NET)

```powershell
.\scripts\build-vbnet.ps1
.\scripts\run-vbnet.ps1
```

This compiles `src\timan-vbnet.vb` into `build\timan_vbnet.exe` with the
Visual Basic compiler that ships with the .NET Framework 4.x, and starts it.
It has the same controls as the C# version, including game controllers.

### Windows (Visual Basic 6)

```powershell
.\scripts\build-vb6.ps1
.\scripts\run-vb6.ps1
```

This compiles `src\timan-vb6.vbp` (with its form, `src\timan-vb6.frm`) into
`build\timan_vb6.exe` and starts it. The VB6 compiler is not part of
Windows, so `build-vb6.ps1` uses the first one it finds:

- Visual Basic 6.0 (`VB6.EXE /make`), from Visual Basic 6.0 or Visual Studio
  6.0, or its path passed with `-Vb6`. Compiler errors are written to
  `build\timan_vb6.log`.
- [twinBASIC](https://twinbasic.com/), a VB6-compatible compiler, installed in
  `%LOCALAPPDATA%\Programs\twinBASIC`, or the path of `twinBASIC.exe` passed with
  `-TwinBasic`.
  The script converts the form to a twinBASIC project in `build\twinbasic` and
  builds it there.

The finished program runs
on current Windows, which still includes the VB6 runtime. It has the same
controls as the C# version, including game controllers.

### Windows (VBScript)

```powershell
.\scripts\run-vbs.ps1
```

`src\timan.hta` is an HTML Application: double-click it, or use the script,
and Windows runs it with `mshta.exe`. There is nothing to build or install. It
has the same controls as the Windows version, without game controller support.
Microsoft is phasing VBScript out of Windows; while it is still installed (as on
Windows 11 24H2), this version works.

### PHP (terminal)

```powershell
.\scripts\run-php.ps1
```

`src\timan.php` plays in a terminal window at least 40 columns by 26 rows,
such as Windows Terminal. It needs PHP 8.1 or later. On Windows it uses PHP's
FFI extension to read keys and play sound, which the script turns on for the
run; outside the script, run `php -d extension=ffi -d ffi.enable=true
src/timan.php`. On macOS and Linux, run `php src/timan.php`. It has the same
keys as the Windows version.

## Gameplay

A white gate above the ghost spawn prevents the player from entering the pen
while allowing ghosts through.

### [TI BASIC](https://en.wikipedia.org/wiki/TI_BASIC_(TI_99/4A))

`src\timan.bas` is a numbered program using built-in TI BASIC. Each accepted
move advances all four creatures one turn.

The 22-by-17 maze uses `#` for walls, `.` and `o` for regular and power pellets,
`T` for the player start, and `G` for the shared ghost spawn. W, X, Y, and Z are
the red, pink, cyan, and orange ghosts. Ghosts cycle through scatter and chase
phases, using their classic corner targets during scatter. In chase, W targets
the player, X aims four tiles ahead of the player's last move, Y targets beyond
the player relative to W, and Z chases when more than eight grid steps away or
heads toward the bottom-left corner when closer. A power pellet makes ghosts
vulnerable for 30 turns and gives them a randomized target each turn. These
targets are calculated without scanning the maze for pellets; open left and
right edges wrap around.
The five-digit High Score always stays at least as large as the current Score.
It is kept for the current run only; built-in TI BASIC does not provide
disk-file access. N starts a new game at any time, and Game Over and the
cleared-maze screen offer N for a new game or Q to quit.

### [TI Extended BASIC](https://en.wikipedia.org/wiki/TI_BASIC_(TI_99/4A)#Extended_BASIC)

`src\timan.xb` runs in real time on the Extended BASIC cartridge. The player
and ghosts are sprites, so the maze is drawn once and only eaten pellets are
redrawn. The player keeps moving in its last direction; a turn pressed early
is remembered and taken at the next opening. Ghosts follow corridors and, at
junctions, choose the legal neighbor closest to their target without
reversing, breaking ties in up/left/down/right order. They use the same chase
targets as the assembly version, start one at a time from the pen, and cycle
through scatter and chase phases, reversing at each change. A power pellet
turns them blue for 40 steps: they reverse, slow to half speed, wander toward
random targets, and flash white in the last 10 steps. Clearing the maze starts
a new level with the same score and lives. N starts a new game at any time.
After Game Over, N or the joystick fire button starts a new game and keeps the
High Score; Q quits.

### [Assembly](https://en.wikipedia.org/wiki/Assembly_language)

`src\timan.a99` runs in real time. Like the Extended BASIC version, the
player and ghosts are hardware sprites: the player faces its direction of
travel and opens and closes its mouth as it moves, ghosts have eyes, and
frightened ghosts show a blue scared face. A READY message shows during the
start jingle, and when the player is caught the ghosts vanish and the mouth
closes during the death sound. Each ghost chooses a legal neighboring tile
closest to its target, avoids reversing unless forced, and breaks ties in
up/left/down/right order. W targets the player, X aims four tiles ahead, Y
reflects a point two tiles ahead across W, and Z chases when more than eight
tiles away or targets the bottom-left corner when closer. Ghosts cycle through
timed scatter and chase phases, targeting the red, pink, cyan, and orange
corners during scatter. During the 60-tick power effect, ghosts are blue and
choose varied legal directions. In its final 12 ticks, they flash between
blue and white every two ticks. Eaten ghosts return to the lair
and queue at the shared spawn; they are released one at a time after the power
effect ends and the gate is clear. Head-on position swaps between Pac-Man and
a ghost also count as collisions. Clearing the maze starts a new level while
preserving score and lives. High Score never falls below Score. N starts a
new game at any time, including at GAME OVER, and keeps the High Score. The five-digit
High Score is kept for the current run only; persistent disk saving is
temporarily disabled while its DSR file-I/O path is being validated.

### Windows (C#)

`src\timan.cs` is a Windows Forms port of the assembly version. It uses the
same maze, ghost targets, scatter/chase phases, scoring, 8x8 patterns, and
TMS9918A colours, drawn three screen pixels per TI pixel (scaled up on
high-DPI displays). The player and ghosts glide smoothly between tiles,
frightened ghosts move at half speed and flash white near the end, power
pellets blink, and the walls flash when the maze is cleared. The High Score is
saved in `data\high_score.txt`.

All the PC versions except the browser one share this file: it holds the High
Score as plain digits. Each version finds it next to its own folder (`..\data`
from `build\` or `src\`), and creates it on the first new High Score. To reset
the High Score, delete the file or set it to `0`.

### Python (Pygame)

`src\timan.py` is a line-for-line port of the Windows version, with the same
rules, graphics, smooth movement, and controls. It shares the Windows version's
High Score file, on macOS and Linux too.

### Windows (x86-64 assembly)

`src\timan.asm` is a native Windows port in x86-64 assembly that calls
the Win32 API directly, with no runtime beyond the C library start-up code. It
plays like the C# and Python versions. The board is drawn at the TI's own
resolution, 152 by 200 pixels, into a frame buffer that GDI scales up with
sharp pixels. The text uses a Windows font. It shares the same High Score file.

### Web browser (JavaScript)

`src\timan.html` is a single-file browser port with the same
rules, graphics, smooth movement, and sound as the C# and Python versions. It
uses no libraries: a canvas for graphics, drawn at TI resolution and scaled up
with sharp pixels, Web Audio for sound, and the Gamepad API for controllers.
The game starts from a "PRESS ANY KEY" screen because browsers only allow sound
after a key press or click. The High Score is kept in the browser's local
storage, separately from the other PC versions.

### Java

`src\timan.java` is a port of the Python version that uses only Java's
standard library: Swing for the window and `javax.sound.sampled` for sound. It
has the same rules, graphics, smooth movement, and sound, and shares the same
High Score file. Java has no built-in game controller support, so it is played
with the keyboard only.

### Windows (VB.NET)

`src\timan-vbnet.vb` is a line-for-line translation of the C# version into
VB.NET, with the same graphics, smooth movement, sound, game controller
support, and High Score file.

### Windows (Visual Basic 6)

`src\timan-vb6.frm` ports the game to Visual Basic 6 with the Windows API: the
maze is kept in an off-screen GDI bitmap and copied to the window each frame with
`BitBlt`, and the sprites are drawn over it. It has the same rules, graphics,
smooth movement, sound, and game controller support as the C# version, and
shares the same High Score file.

### Windows (VBScript)

`src\timan.hta` is written in VBScript and draws on an HTML canvas. It has the
same rules, graphics, and smooth movement as the C# version, and shares the
same High Score file. The window is drawn at 100% scale, so it looks smaller on
screens with display scaling turned up.

### PHP (terminal)

`src\timan.php` draws the maze with coloured characters, two per tile, and
moves one tile per step like the TI versions. Walls are blue blocks, the player
is a yellow block whose mouth faces its direction, and ghosts are coloured
blocks with eyes. It has the same rules and shares the same High Score file.

## Sound

All versions use original sound effects in the style of the arcade game: a
start jingle, alternating chomps for pellets, a rising arpeggio for power
pellets, a fast rising sweep when a ghost is eaten, a falling wobble on death,
and short tunes for clearing the maze and game over.

- Assembly: writes the TMS9919 sound chip directly. Tone 1 plays effects;
  tone 2 plays a background siren, which turns into a lower, faster warble
  while ghosts are blue. Q silences the sound before resetting.
- TI BASIC: uses `CALL SOUND`. Each move plays a soft step, or a low warble
  while ghosts are blue.
- Extended BASIC: uses `CALL SOUND`. A siren rises and falls with each step,
  or warbles low while ghosts are blue, and pellets add a chomp on top.
- Windows: a small square-wave synthesizer plays the assembly version's effect
  tables and siren through the Windows audio output, as two voices like
  the TMS9919's tone channels.
- Python: renders the same effect tables and siren as square waves with
  Pygame's mixer, playing effects and the looping siren on two channels.
- x86-64 assembly: the same two-voice square-wave synthesizer as the C#
  version, refilling `waveOut` buffers from the main loop.
- JavaScript: renders the same effect tables and siren as square waves with
  Web Audio, like the Python version.
- Java: the same two-voice square-wave synthesizer as the C# version, streamed
  through `javax.sound.sampled` from a background thread.
- VB.NET: the same synthesizer as the C# version.
- Visual Basic 6: the same two-voice synthesizer, refilling `waveOut` buffers
  from the frame timer.
- VBScript: writes each effect and the siren once as WAV files to the temp
  folder, then plays them with Windows Media Player: effects on one player and
  the looping siren on another.
- PHP: renders each effect as a WAV in memory and plays it with Windows'
  `PlaySound`, which plays one sound at a time, so there is no siren. It is
  silent on macOS and Linux.

## Compatibility notes

TI BASIC uses built-in features only:
`CALL CLEAR`, `CALL SCREEN`, `CALL COLOR`, `CALL CHAR`, `CALL HCHAR`,
`CALL KEY`, `DATA`/`READ`, arrays, and standard string/numeric functions. It
draws on the 32-column text screen, so no Extended BASIC graphics or
cartridge-specific routines are needed.

TI BASIC keeps the program and its variables in the 16 KB of video memory, and
a disk controller reserves part of it for file buffers. To leave room, the maze
is stored as 22 strings of digits rather than a numeric array. If
`MEMORY FULL` still appears, free two file buffers before loading:
`CALL FILES(1)`, then `NEW`, then `OLD DSK2.TIMAN_BAS`.

Extended BASIC needs the Extended BASIC cartridge and uses its sprites,
multi-statement lines, `IF THEN ELSE`, `DISPLAY AT`, and logical
operators.

All versions use a black background, solid blue walls, white text, centered
pellet dots and round power-ups, a yellow right-facing open-mouth player
sprite, and colored ghost sprites with rounder tops and flatter bottoms. The
assembly version requires a 32 KB memory expansion in Classic99 or on the
physical TI-99/4A.

## Ghosts

| Color  | Name (NA)       | Name (JP)            | Behavior                                                               |
| ------ | --------------- | -------------------- | ---------------------------------------------------------------------- |
| Red    | Shadow "Blinky" | Oikake "Chaser"      | Follows directly.                                                      |
| Pink   | Speedy "Pinky"  | Machibuse "Ambusher" | Chases towards the spot 4 tiles in front.                              |
| Cyan   | Bashful "Inky"  | Kimagure "Fickle"    | Aims twice as far from Blinky as a spot two tiles ahead of the player. |
| Orange | Pokey "Clyde"   | Otoboke "Stupid"     | Chases directly, when over an 8-Dot radius.                            |

## Score

| Object | Points |
| --- | --- |
| . | 10 |
| o | 50 |
| 1st Ghost | 200 |
| 2nd Ghost | 400 |
| 3rd Ghost | 800 |
| 4th Ghost | 1600 |

## [TI-99/4A](https://en.wikipedia.org/wiki/TI-99/4A)

| Specification | Details |
| --- | --- |
| Developer | Texas Instruments |
| Manufacturer | Texas Instruments |
| Type | Home computer |
| Released | 1981-06 |
| Introductory price | 525 USD |
| Discontinued | 1984-03 |
| Media | ROM cartridge, cassette, floppy disk |
| Operating system | TI BASIC |
| CPU | TMS9900 @ 3 MHz |
| Memory | 16 KB RAM, 256 bytes scratchpad RAM |
| Graphics | TMS9918A |
| Sound | TMS9919 / SN94624 |

## Author

- [Simon Charest](mailto:simoncharest@gmail.com), Developer

## Technologies

- [Visual Studio Code](https://code.visualstudio.com/)
- [Copilot](https://copilot.com/)
- [Claude](https://claude.ai/)
- [TI BASIC](https://en.wikipedia.org/wiki/TI BASIC)
- [Assembly](https://en.wikipedia.org/wiki/TMS9900)
- [C#](https://learn.microsoft.com/en-us/dotnet/csharp/) and Windows Forms
- [Python](https://www.python.org/) and [Pygame](https://www.pygame.org/)
- [NASM](https://www.nasm.us/) and [MinGW-w64](https://www.mingw-w64.org/) for the x86-64 assembly version
- [JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript), HTML canvas, and Web Audio
- [Java](https://dev.java/) and Swing
- [VB.NET](https://learn.microsoft.com/en-us/dotnet/visual-basic/), Visual Basic 6, and VBScript
- [PHP](https://www.php.net/)
- [PowerShell](https://learn.microsoft.com/en-us/powershell/)
- [Classic99](https://harmlesslion.com/software/classic99/)
- [GitHub](https://github.com/Simon-Charest/timan)

## Acknowledgments

| Credit | Details |
| --- | --- |
| Title | [Pac-Man](https://en.wikipedia.org/wiki/Pac-Man) \| Puck Man (JP) |
| Developer | [Namco](https://en.wikipedia.org/wiki/Namco) |
| Publishers | Namco (JP/DE) & [Midway Manufacturing](https://en.wikipedia.org/wiki/Midway_Games) (NA/FRA) |
| Designer | [Toru Iwatani](https://en.wikipedia.org/wiki/T%C5%8Dru_Iwatani) |
| Programmers | [Shigeo Funaki](https://www.mobygames.com/person/631953/shigeo-funaki/) & [Shigeichi Ishimura](https://www.mobygames.com/person/224338/) |
| Artist | [Hiroshi Ono](https://en.wikipedia.org/wiki/Hiroshi_Ono_(artist)) |
| Composers | Shigeichi Ishimura & [Toshio Kai](https://vgdensetsu.net/toshiokai/) |
| Releases | 1980-05-22 (JP) & 1980-10 (US) |
