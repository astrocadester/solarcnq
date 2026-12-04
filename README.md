# Solar Conqueror

November 1982 on Bally Astrocade

The game's release date is 1982 on the game box and 1981 on the cartridge.

Solar Conqueror is a top-down viewed shoot 'em up with multidirectional shooting and movement similar to Asteroids or Robotron. The war hungry DEMENS are threatening to wipe out the player's race with a radiation death ray and therefore the player has to conquer their solar systems.

Each solar system consists of two or four planets and to conquer them all planets have to be defeated. In each screen a planet is located to the far right of the screen and from it various alien defenders will appear. To defeat the planet and move on to the next one the player has to kill all the enemies while avoiding getting hit by them. There are three different enemies: kamikaze combat ships, ground-to-air missiles and super fighting (killer) satellites. There are also asteroids floating around the planets that has to be avoided. Larger planets have stronger gravity which leads to the spaceship being harder control. The effect of the gravity increases as the ship gets closer to the planet.

The game can be played by up to four players. Before starting out it's possible to choose how many lives each player should have and at what levels they should start on, thereby handicapping more skilled players. Any contact with an enemy, a projectile or a planet leads to a lost life but a new one is given for each solar system conquered.

Design by	Scot L. Norris
Audio by	Scot L. Norris
Programmed by	Thomas McHugh
Graphics by	Julie Malan

Developers
Action Graphics

Publishers
Astrocade


## Project layout

`src/solarcnqp/solarcnqp.asm`  
Independent original-address Z80 disassembly of solarcnqp.

`src/solarcnqp28/solarcnqp28.asm`  
Independent original-address Z80 disassembly of solarcnqp28.

`src/solarcnqp39/solarcnqp39.asm`  
Independent original-address Z80 disassembly of solarcnqp39.

`src/solarcnq/solarcnq.asm`  
Independent original-address Z80 disassembly of solarcnq.

`HVGLIB.H`  
Shared Astrocade hardware and BIOS definitions.

`tools/zmac`, `tools/zmac.exe`  
Bundled native assemblers for Linux and Windows.

`build/`  
Ignored assembly output, listings and extracted comparison images.

`roms/original/`  
Four original reference cartridge archives.

`roms/*.bin`, `roms/*.zip`  
Ignored generated MAME cartridge images and sets.

`docs/`  
Runtime scan and original prototype documentation.

`images/solarcnq-memory-map.svg`  
Editable production cartridge 64 KB address-space map.

## Build

Linux:

```sh
./build.sh
./build.sh -solarcnqp28
```

Windows:

```bat
build.bat
build.bat -solarcnqp28
```

Both builds use zmac v1.3, assemble all four sets by default, verify the entire 8192-byte image against the original archive and SHA-1, and package verified MAME ROMs under roms/. A mismatch stops packaging and retains the comparison images in build/. No Python, zout/ or GitHub Actions.

**Verification status (December 4, 2026):** User-executed Linux builds of v20261204-0001 through v20261204-0004 passed all four original-ROM byte comparisons. Revisions v20261204-0005 and v20261204-0006 require a new native build test; Windows remains untested.

```sh
mame astrocde -cart roms/scnquer.bin -window -skip_gameinfo
```

## ROM organization

| ROM set | Original ROM member | SHA-1 |
|---|---|---|
| solarcnqp | solarcnqp.bin | `99139da1e5b8a52251033de6902b537d3f9ab6bc` |
| solarcnqp28 | solarcnqp28.bin | `90900ec2c1fb9d476db22fd479400a6315230f9f` |
| solarcnqp39 | solarcnqp39.bin | `eba87f0296ff0759eb25a094ea98fd05d9eb91b6` |
| solarcnq | scnquer.bin | `3185285687a1b4f643329bea94cba398e1b3ed4b` |

| Region | Ownership and purpose |
|---|---|
| $0000–$1FFF | Astrocade BIOS ROM |
| $2000–$2018 | Cartridge header and restart vectors |
| $2019–$3FFF | Cartridge game code and data, including sound interpreter |
| $4000–$4FFF | Video RAM and game state |
| $5000–$FFFF | Expansion-dependent address space |

![Solar Conqueror Astrocade memory map](images/solarcnq-memory-map.svg)

## Sound interpreter architecture

All four cartridges contain a native indexed sound interpreter, with 14, 15, 16 and 16 commands respectively. DE points into the command stream; a little-endian dictionary selects the Z80 handler through JP (HL). The three banks of eight sound event records select streams by priority. Two modulation records share a periodic service across all four revisions. The source expresses known commands symbolically and preserves unresolved sequences at their original addresses. See [runtime scan](docs/RUNTIME-SCAN.md) for handler semantics and stream inventory.

## Remaining reverse engineering

Recover event identities from gameplay call sites, resolve early prototype stream anomalies, classify startup/BIOS calls, graphics and native object processing. Unclassified regions remain explicit original bytes pending instruction and data analysis. Native MAME execution tracing remains outstanding.

## References

- [Coloring Book project](https://github.com/lizard43/colbook)
- [Cosmic Raiders](https://github.com/lizard43/cosmicrdb)
- [Runtime scan](docs/RUNTIME-SCAN.md)

Comparative RE: [cross-ROM equivalence](docs/CROSS-ROM.md). Each cartridge remains an independent assembly product.

Build compatibility update (v20261204-0007): the previous Linux build stopped at unsupported two-operand DS fill directives. All three fill regions use explicit DB bytes; native regression verification is pending.

Verification update: v20261204-0007 passed all four Linux native builds and full original-ROM comparisons. v20261204-0008 expands object and pattern recovery; native verification is pending.

Verification update: v20261204-0008 passed all four Linux native builds. v20261204-0009 adds prototype graphics tables and movement/rendering routines; native verification pending.

Verification update: v20261204-0009 passed all four Linux native builds. v20261204-0010 adds native gameplay and indexed BIOS operand recovery; verification pending.

Verification update: v20261204-0010 passed all four Linux builds. v20261204-0011 expands native control-flow recovery; native verification pending. See [native RE boundaries](docs/NATIVE-RE-BOUNDARIES.md).
