# Solar Conqueror

This project is a byte-exact disassembly of four **Solar Conqueror** cartridge revisions for the Bally Professional Arcade / Astrocade, developed by Action Graphics and published by Astrocade.

|  |  |
| --- | --- |
| Cartridge ROM | 8 KB at `$2000-$3FFF` |
| Assembler | Bruce Norskog's zmac 1.3 |
| MAME packages | `roms/solarcnqp.zip`, `roms/solarcnqp28.zip`, `roms/solarcnqp39.zip`, `roms/solarcnq.zip` |

## The game

Solar Conqueror is a multidirectional space shooter. Players defend their race against the DEMENS by conquering solar systems, defeating planetary defenders and avoiding asteroids. Larger planets exert stronger gravity. Up to four players may participate, with selectable starting conditions and ship counts.

The game box dates the release to 1982; the cartridge carries a 1981 date.

## Project layout

| Path | Contents |
| --- | --- |
| `src/solarcnqp/solarcnqp.asm` | Independent annotated Z80 cartridge source |
| `src/solarcnqp28/solarcnqp28.asm` | Independent annotated Z80 cartridge source |
| `src/solarcnqp39/solarcnqp39.asm` | Independent annotated Z80 cartridge source |
| `src/solarcnq/solarcnq.asm` | Independent annotated Z80 cartridge source |
| `HVGLIB.H` | Astrocade system equates and UPI macros |
| `build.sh` | Linux assembly, verification and MAME packaging |
| `build.bat`, `build.ps1` | Windows assembly, verification and MAME packaging |
| `tools/zmac`, `tools/zmac.exe` | Bundled zmac 1.3 |
| `roms/original/` | Original cartridge reference archives |
| `build/` | Generated binaries and listings |
| `roms/` | Generated MAME cartridge packages |
| `docs/` | Technical analysis and original prototype documentation |
| `images/` | Cartridge artwork and memory maps |

## ROM organization

| ROM set | Original member | SHA-1 |
| --- | --- | --- |
| solarcnqp | `solarcnqp.bin` | `99139da1e5b8a52251033de6902b537d3f9ab6bc` |
| solarcnqp28 | `solarcnqp28.bin` | `90900ec2c1fb9d476db22fd479400a6315230f9f` |
| solarcnqp39 | `solarcnqp39.bin` | `eba87f0296ff0759eb25a094ea98fd05d9eb91b6` |
| solarcnq | `scnquer.bin` | `3185285687a1b4f643329bea94cba398e1b3ed4b` |

### Prototype

| Address | Contents |
| ---: | --- |
| `$2000-$2018` | Cartridge header and restart vectors |
| `$314C-$3193` | Sound event records |
| `$3409` | Sound event selector |
| `$3472` | Sound interpreter |
| `$351B` | 14-entry command dictionary |
| `$3537` | Periodic sound service |
| `$3700` | Graphics pointer table |

![Solar Conqueror Prototype Z80 memory map](images/solarcnqp-memory-map.svg)

### Prototype 28

| Address | Contents |
| ---: | --- |
| `$2000-$2018` | Cartridge header and restart vectors |
| `$3510-$3557` | Sound event records |
| `$3699` | Sound event selector |
| `$3702` | Sound interpreter |
| `$37BA` | 15-entry command dictionary |
| `$37D8` | Periodic sound service |
| `$38B0` | Graphics pointer table |

![Solar Conqueror Prototype 28 Z80 memory map](images/solarcnqp28-memory-map.svg)

### Prototype 39

| Address | Contents |
| ---: | --- |
| `$2000-$2018` | Cartridge header and restart vectors |
| `$3DEE-$3E35` | Sound event records |
| `$3E3F` | Sound event selector |
| `$3EA5` | Sound interpreter |
| `$3F59` | 16-entry command dictionary |
| `$3F79` | Periodic sound service |
| `$3D5E` | Graphics pointer table |

![Solar Conqueror Prototype 39 Z80 memory map](images/solarcnqp39-memory-map.svg)

### Production

| Address | Contents |
| ---: | --- |
| `$2000-$2018` | Cartridge header and restart vectors |
| `$3DEE-$3E35` | Sound event records |
| `$3E3F` | Sound event selector |
| `$3EA5` | Sound interpreter |
| `$3F59` | 16-entry command dictionary |
| `$3F79` | Periodic sound service |
| `$3D5E` | Graphics pointer table |

![Solar Conqueror Production Z80 memory map](images/solarcnq-memory-map.svg)

## Code architecture

### Astrocade User Program Interface

The cartridge uses native Z80 gameplay code and Astrocade UPI services, including indexed lookup, display and random-number operations. No general-purpose TERSE runtime has been identified.

### Native object processing

Indexed object records hold movement and display state. Native routines update coordinates, evaluate bounds and overlap, allocate slots and select graphics descriptors. Interrupt services coordinate recurring frame updates.

### Graphics and scoring

Graphics records contain dimensions and packed two-bit pixels. The assembly displays each bitmap row inline using dots and color indices 1–3. Score updates use packed BCD arithmetic.

### Sound interpreter

All four revisions contain an indexed sound command interpreter. The vocabulary expands from 14 to 15 to 16 commands. DE points into the command stream; the command dictionary selects a native handler. Event records provide priority and stream pointers, and periodic services update two modulation records.

See [Runtime analysis](docs/RUNTIME-SCAN.md), [Cross-ROM equivalence](docs/CROSS-ROM.md) and [Native RE boundaries](docs/NATIVE-RE-BOUNDARIES.md).

## Build

Both scripts use the bundled zmac 1.3 assembler.

Linux:

```sh
./build.sh
```

Windows 10/11:

```bat
build.bat
```

Each script prepares output, assembles the selected native sources, verifies all 8192 bytes against the corresponding original cartridge, and packages the MAME ROM set. All four sets build by default. To select one set, use its name with a leading hyphen (for example, `./build.sh -solarcnqp28`).

Generated binaries and listings are placed in `build/`; MAME cartridge packages are placed in `roms/`.

Revision v20261204-0011 passed all four Linux builds. Revision v20261204-0012 requires a new regression build. Windows execution has not been verified.

## Run in MAME

From the project directory:

```sh
mame astrocde -window -skip_gameinfo -cart roms/scnquer.bin
```

The Astrocade system ROM must be available to MAME.

## Credits

- Scot L. Norris — design and audio
- Thomas McHugh — programming
- Julie Malan — graphics
- Action Graphics — development
- Astrocade — publishing
- Richard C. Degler, Adam Trionfo, and Lance F. Squire — HVGLIB.H history and transcription
