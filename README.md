# solarcnq
Solar Conqueror 太陽の征服者 Disassembly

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


## Disassembly

**Revision:** `v20261204-0003`

Four independent 8 KB cartridge source trees, all at $2000–$3FFF. Each is the single authoritative assembly source for its ROM revision. The initial source identifies the cartridge restart vectors and the late-revision sound dispatcher, port-write handlers and command table. Remaining unclassified bytes are explicit DB records pending analysis.

| ROM set | Assembly source | Original SHA-1 |
|---|---|---|
| solarcnqp | [src/solarcnqp/solarcnqp.asm](src/solarcnqp/solarcnqp.asm) | `99139da1e5b8a52251033de6902b537d3f9ab6bc` |
| solarcnqp28 | [src/solarcnqp28/solarcnqp28.asm](src/solarcnqp28/solarcnqp28.asm) | `90900ec2c1fb9d476db22fd479400a6315230f9f` |
| solarcnqp39 | [src/solarcnqp39/solarcnqp39.asm](src/solarcnqp39/solarcnqp39.asm) | `eba87f0296ff0759eb25a094ea98fd05d9eb91b6` |
| solarcnq | [src/solarcnq/solarcnq.asm](src/solarcnq/solarcnq.asm) | `3185285687a1b4f643329bea94cba398e1b3ed4b` |

All four revisions contain the cartridge-local sound interpreter: 14 commands in the first prototype, 15 in prototype 28, and 16 in prototype 39 and production. See [initial runtime scan](docs/RUNTIME-SCAN.md).

## Build

Linux: `./build.sh` builds all four sets; `./build.sh -solarcnqp28` selects one. Windows: `build.bat` or `build.bat -solarcnqp28`. Bundled zmac v1.3 is used directly. Linux requires unzip, zip, cmp, sha1sum and stat; Windows requires PowerShell. Output is under `build/<romset>/`, with the original MAME member name, listing and ZIP. Original archives are unchanged. No Python or GitHub Actions.

**Verification status:** All original images decompressed and CRC32-verified; SHA-1 values calculated from the images. The user verified all four native zmac builds byte-identical at v20261204-0001 and v20261204-0002. The expanded v20261204-0003 sources require a new native build check.
