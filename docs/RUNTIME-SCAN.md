# Solar Conqueror Runtime Scan

Revision: v20261204-0006

All four ROM images were decompressed and CRC32-verified. Each is 8192 bytes at $2000–$3FFF.

| Set | CRC32 | JP (HL) byte candidates |
|---|---|---|
| solarcnqp | 4A229478 | $2421, $285E, $2863, $2F5B, $307D, $3484, $3F5B |
| solarcnqp28 | 0709B022 | $25A5, $25AC, $3441, $3714 |
| solarcnqp39 | 8612CC7A | $22DA, $26DC, $2DC8, $3EB7 |
| solarcnq | D15CE025 | $22DA, $26DC, $2DC8, $3EB7 |

Opcode-byte candidates do not establish executable reachability.

## Sound interpreter

Prototype 39 and production contain matching dispatcher bytes at $3EA5–$3EB7. DE points into the stream. The dispatcher pushes its own address as the handler return, reads one command byte, doubles the index using two ADD HL,BC instructions, loads the little-endian target from $3F59 and jumps through HL. Commands 0–7 select ports $10–$17, consume one operand byte, output it and return to the dispatcher. The remaining eight command handlers and operand formats require further audit. The dictionary spans $3F59–$3F78.

## Next analysis

Classify header/menu descriptors and BIOS inline service operands; recover startup control flow, early-prototype dispatch candidates, sound handler semantics, stream records, graphics descriptors and native object processing. Use common labels only for verified equivalent routines. Retain original ROM bytes and independently assemble every revision before claiming build verification.

## Four-revision sound interpreter comparison

| Set | Loop | Dispatch | Table | Entries |
|---|---|---|---|---:|
| solarcnqp | $3472 | $3484 | $351B | 14 |
| solarcnqp28 | $3702 | $3714 | $37BA | 15 |
| solarcnqp39 | $3EA5 | $3EB7 | $3F59 | 16 |
| solarcnq | $3EA5 | $3EB7 | $3F59 | 16 |

The earlier tables end immediately before the periodic sound update routine (at $3537 and $37D8 respectively). Do not interpret its first instruction bytes as dictionary entries. All four use the same DE stream pointer and indexed indirect jump.

| Function | Prototype | Prototype 28 | Late revisions | Operand bytes |
|---|---|---|---|---:|
| Write ports $10–$17 | $00–$07 | $00–$07 | $00–$07 | 1 |
| Write eight bytes from ROM | — | $08 | $08 | 2 |
| Clear ports | — | — | $09 | 0 |
| Configure modulator 1 | $08 | $09 | $0A | 6 |
| Configure modulator 2 | $09 | $0A | $0B | 6 |
| Set auxiliary countdown | $0A | $0B | $0C | 1 |
| Yield and save stream | $0B | $0C | $0D | 1 |
| End/restore stream | $0C | $0D | $0E | 0 |
| Absolute stream jump | $0D | $0E | $0F | 2 |

The modulator setup consumes six stream bytes: initial control byte, four parameters, and a final parameter. It initializes two additional record bytes to 1 and 0. Control bit 2 sets the main countdown to $FF. Detailed modulation field meanings and tick timing remain to be audited. Early end/restore behavior differs from late revisions; the table describes the common role, not exact equivalence.

Baseline v20261204-0001: user reported all four native ZMAC builds byte-identical (32768 bytes). This revision requires a fresh build check.

## Periodic modulation service

The same 135-byte periodic service is present in all four revisions, with relocated internal calls and jumps. Native instruction boundaries have been checked against the address-annotated bytes of the previously verified source.

| Set | Periodic service | Modulator service |
|---|---|---|
| solarcnqp | $3537 | $3552 |
| solarcnqp28 | $37D8 | $37F3 |
| solarcnqp39 / solarcnq | $3F79 | $3F94 |

Shared RAM: $4F44 current stream pointer; $4F46 saved stream pointer; $4F48 playback-active state; $4F49 auxiliary countdown; $4F4A main countdown. Modulator records occupy $4F4B–$4F52 and $4F53–$4F5A.

| Record offset | Meaning from native instructions |
|---:|---|
| 0 | Control flags |
| 1 | Current update countdown (initialized to 1) |
| 2 | Reload interval |
| 3 | Lower bound |
| 4 | Upper bound |
| 5 | Step magnitude |
| 6 | Current accumulator (initialized to zero) |
| 7 | Output port |

Control bit 7 enables the record; bit 0 selects negative step; bit 1 toggles direction at a boundary; bit 2 holds the main countdown at 2 on each active tick (setup initially writes $FF); bit 3 increments step at a boundary; bit 4 selects a refresh-register-derived value rather than the accumulator path. The random reduction loop uses upper minus lower as divisor; its normal operation requires a nonzero range. These are static instruction semantics, not measured audio or timing.

Earlier prototype command handlers are now native assembly too. Their end/reset paths differ in when modulators and hardware are cleared; preserve those differences. User verified v20261204-0002 at commit 5a90ce8: all four native zmac builds matched all 32768 original bytes. The new revision needs the same independent check.

## Sound event records and streams

User-executed Linux build at acd7eff (v20261204-0003) passed all four native assembly and byte comparisons (32,768 bytes).

All revisions select from three banks of eight pending event bits. Each record contains a priority byte and little-endian stream pointer. The selector clears the pending bank, scans bits from low to high, saves the current stream pointer when priority equals 1, rejects lower priorities, and rejects equal priorities while the auxiliary countdown is nonzero. Accepted records install priority and stream pointer and clear both countdowns. The scheduler resumes when the main countdown reaches zero. Event names await call-site analysis.

| ROM | Event records | Selector | Unique entry addresses | Classified commands | Register images |
|---|---|---|---:|---:|---:|
| solarcnqp | $314C–$3193 | $3409 | 14 | 126 | 0 |
| solarcnqp28 | $3510–$3557 | $3699 | 12 | 57 | 11 |
| solarcnqp39 | $3DEE–$3E35 | $3E3F | 14 | 138 | 15 |
| solarcnq | $3DEE–$3E35 | $3E3F | 14 | 138 | 15 |

Static stream paths (yield is treated as eventual continuation, not immediate execution):

### solarcnqp

- $3194: end, 9 commands
- $31A5: end, 1 commands
- $31B7: end, 1 commands
- $31E1: loop, 18 commands
- $31F6: loop, 10 commands
- $320B: end, 19 commands
- $3220: end, 11 commands
- $3235: end, 13 commands
- $324E: end, 15 commands
- $326B: end, 10 commands
- $327E: end, 11 commands
- $3298: end, 20 commands
- $32AF: end, 11 commands
- $32C9: end, 11 commands

### solarcnqp28

- $3558: end, 3 commands
- $3582: loop, 8 commands
- $358E: loop, 5 commands
- $359A: end, 5 commands
- $35A9: unresolved, 4 commands
- $35ED: end, 6 commands
- $35F9: end, 8 commands
- $3609: end, 10 commands
- $361D: end, 4 commands
- $3645: end, 8 commands
- $3651: end, 5 commands
- $3660: end, 5 commands

### solarcnqp39

- $383F: end, 7 commands
- $3860: end, 11 commands
- $3887: loop, 5 commands
- $389F: end, 8 commands
- $38BF: end, 7 commands
- $38D0: end, 19 commands
- $38FB: end, 6 commands
- $390D: end, 8 commands
- $392D: end, 7 commands
- $3946: end, 7 commands
- $395F: end, 15 commands
- $3998: end, 7 commands
- $39B1: end, 8 commands
- $39D9: end, 23 commands

### solarcnq

- $383F: end, 7 commands
- $3860: end, 11 commands
- $3887: loop, 5 commands
- $389F: end, 8 commands
- $38BF: end, 7 commands
- $38D0: end, 19 commands
- $38FB: end, 6 commands
- $390D: end, 8 commands
- $392D: end, 7 commands
- $3946: end, 7 commands
- $395F: end, 15 commands
- $3998: end, 7 commands
- $39B1: end, 8 commands
- $39D9: end, 23 commands

The first prototype has two immediate END entry bytes followed by other material; their meaning is unresolved. Prototype 28 has an unresolved path at $35A9 that reaches bytes also referenced as a register image. These paths remain unclassified rather than inventing an operand format. Earlier prototype sound behavior needs tracing. The new source has not yet undergone native assembly comparison.

## Native entry and data pass

User verified v20261204-0004 (9634938): all four ROMs byte-identical with bundled zmac. New assembly verification remains pending.

| Set | Native bytes | Text bytes | Fill bytes | Remaining raw bytes |
|---|---:|---:|---:|---:|
| solarcnqp | 44 | 40 | 190 | 7109 |
| solarcnqp28 | 51 | 40 | 864 | 6455 |
| solarcnqp39 | 21 | 40 | 0 | 7122 |
| solarcnq | 21 | 40 | 0 | 7122 |

Interrupt save/restore sequences, selected restart helpers, menu strings and uniform FF fill runs are explicit. BIOS inline operand boundaries and remaining startup code are open. Raw counts refer to address-annotated DB records, not necessarily executable code.

## Comparative native pass

Production is the primary analysis target. Transfer complete byte-matching instruction/data regions to other revisions only after checking destination boundaries. Each ASM is independent; no inter-cartridge source includes or build dependencies. All previously verified reference ROMs remain unchanged. Native verification of revisions 0005 and 0006 is pending.

| Set | Newly classified bytes | Remaining raw DB bytes |
|---|---:|---:|
| solarcnqp | 180 | 6929 |
| solarcnqp28 | 162 | 6293 |
| solarcnqp39 | 675 | 6447 |
| solarcnq | 675 | 6447 |

See [cross-ROM equivalence](CROSS-ROM.md) for the actual matching regions.

### Build compatibility correction — v20261204-0007

The user-executed v20261204-0006 Linux build stopped at the two `DS count,$FF` directives in solarcnqp.asm. Bundled zmac v1.3 does not accept this syntax. All three affected fill regions (1054 bytes total) now use explicit `DB $FF` under their existing named fill labels. These are classified fill data, not unclassified instructions. A fresh four-ROM native build is required.

## Object and pattern pass — v20261204-0008

User verified v20261204-0007 (51a5a9a): all four native builds matched all 32768 reference bytes and SHA-1 values.

| Set | Newly classified bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 56 | 6873 |
| solarcnqp28 | 141 | 6152 |
| solarcnqp39 | 1394 | 5053 |
| solarcnq | 1394 | 5053 |

Production object routines were decoded once. Early matches allow relocated absolute CALL/JP operands only when the destination remains within cartridge ROM and internal branches relocate consistently; ambiguous matches are left unclassified. Pattern records require dimensions consistent with adjacent pointer boundaries. Native verification of this revision is pending.

## Graphics and movement pass — v20261204-0009

User reported all four native builds passed at v20261204-0008 (f51e96a). Current revision requires a new native check.

| ROM | Native bytes recovered | New dimension-checked patterns | New pointer entries | Total classified bytes | Remaining raw bytes |
|---|---:|---:|---:|---:|---:|
| solarcnqp | 34 | 44 | 60 | 866 | 6007 |
| solarcnqp28 | 34 | 56 | 72 | 1042 | 5110 |
| solarcnqp39 | 296 | 0 | 0 | 313 | 4740 |
| solarcnq | 296 | 0 | 0 | 313 | 4740 |

Prototype pattern tables are bounded by their first target. Pattern width and height are checked against the next distinct pointer; entries that do not fit remain numeric references. Late ROM movement and rendering routines use local labels and preserve original operands. Matching early routines require unique instruction matches with consistent internal branch relocation. No new source dependencies.

## Native gameplay pass — v20261204-0010

User reported all four native builds passed at v20261204-0009 (ec36cef). Current revision requires independent native verification.

| ROM | Newly classified bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 0 | 6007 |
| solarcnqp28 | 0 | 5110 |
| solarcnqp39 | 910 | 3830 |
| solarcnq | 910 | 3830 |

Production instruction sequences were matched across revisions, allowing relocated absolute branch targets and verified INDEXW/INDEXB inline ROM pointers. Internal branches must relocate consistently; ambiguous matches remain raw. Source files remain independent.

## Native control-flow sweep — v20261204-0011

User confirmed all four native builds passed at v20261204-0010 (62f1646). This pass follows known native CALL/JP/JR targets and startup entries recursively, stopping at unknown BIOS operand layouts, indirect transfers, returns, existing classified data and overlapping entries. Address-based native labels are temporary pending semantic analysis. No claim of gameplay semantics or runtime coverage is made solely from byte decoding.

| Set | Native instructions | New bytes | Remaining raw bytes |
|---|---:|---:|---:|
| solarcnqp | 243 | 418 | 5589 |
| solarcnqp28 | 367 | 699 | 4411 |
| solarcnqp39 | 453 | 866 | 2964 |
| solarcnq | 453 | 866 | 2964 |

Native assembly and byte comparison pending.

## Source presentation and targeted RE — v20261204-0012

All four builds passed at v20261204-0011 (7a7f9ab), as reported by the user. Source presentation follows the supplied inline bitmap example and SeaWolf-Missile project layout. Graphics row annotations are decoded directly from the original two-bit pixel values. Four memory maps use the SeaWolf-Missile SVG style.

| Set | Annotated patterns | Pixel rows | Newly classified bytes | Remaining raw bytes |
|---|---:|---:|---:|---:|
| solarcnqp | 43 | 271 | 0 | 5589 |
| solarcnqp28 | 56 | 351 | 0 | 4411 |
| solarcnqp39 | 62 | 333 | 131 | 2833 |
| solarcnq | 62 | 333 | 131 | 2833 |

This pass classifies selected text, lookup data, sound service entry stubs and a native output helper. The remaining BIOS inline streams and gameplay regions require further RE. Native build verification pending.

## Consolidated map and native entry cleanup — v20261204-0013

One production-based memory map represents the common console address space; prototype offsets remain in the README. This pass classifies selected vector words, menu and dispatch tables, native player selection and sound entry stubs, and replaces selected address-based labels with descriptive names.

| Set | New bytes | Labels renamed | Raw remaining |
|---|---:|---:|---:|
| solarcnqp | 57 | 0 | 5532 |
| solarcnqp28 | 51 | 0 | 4360 |
| solarcnqp39 | 68 | 9 | 2765 |
| solarcnq | 68 | 9 | 2765 |

Native verification of 0012 and 0013 remains pending.

## Native gameplay and BIOS operand pass — v20261204-0014

User confirmed all four builds passed at v20261204-0013 (4abf093). This pass decodes additional native gameplay paths, follows direct entry points, and separates selected UPI inline operands from native instructions. Regions with unresolved boundaries remain explicit bytes.

| Set | Native instructions | Newly classified bytes | Remaining raw bytes |
|---|---:|---:|---:|
| solarcnqp | 912 | 2056 | 3476 |
| solarcnqp28 | 304 | 686 | 3674 |
| solarcnqp39 | 780 | 1784 | 981 |
| solarcnq | 780 | 1784 | 981 |

Native verification pending. Semantic interpretation of address-based entries and mixed UPI streams remains incomplete.

## UPI display and data pass — v20261204-0015

User confirmed all four builds passed at v20261204-0014 (72361c0). This pass separates additional BIOS numeric display operands, event-table records, lookup values, palette records and native control routines. Several overlapping instruction/data boundaries in the late ROMs require a separate semantic audit; byte-exact assembly alone does not prove their interpretation.

| Set | New bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 128 | 3348 |
| solarcnqp28 | 274 | 3400 |
| solarcnqp39 | 348 | 633 |
| solarcnq | 348 | 633 |

Native verification pending.

## Regression correction and bitmap alignment — v20261204-0016

The 0015 Linux build passed solarcnqp and solarcnqp28 but failed solarcnqp39 at one-based file position 1550 ($260D). cmp reports octal 42 versus 41, i.e. original $22 versus generated $21. The JR NZ at $260C has next PC $260E, so its destination is $2630 (ADVANCE_PLAYER), not $262F. Corrected both late sources. Production had not been reached by the failed build.

Bitmap comment columns are calculated per pattern from the widest DB operand, aligning the dimensions and every pixel row without excessive horizontal padding. No bitmap bytes changed.

| Set | Patterns aligned | Pixel rows |
|---|---:|---:|
| solarcnqp | 43 | 271 |
| solarcnqp28 | 56 | 351 |
| solarcnqp39 | 62 | 333 |
| solarcnq | 62 | 333 |

All four native builds must be repeated. No new raw-byte classification is claimed in this corrective revision.

## Instruction boundary audit — v20261204-0017

User confirmed all four builds passed at 0016 (07ee37a). The late sources now express the complete JP, NEG and indexed SET instructions previously split across raw and classified bytes. The moving-record pointer table begins at $3688; its three descriptors are at $368E, $3691 and $3694. The player-display helper at $2D6A is expressed in native instructions. Existing symbolic references to former split boundaries retain their original numeric addresses until each is audited separately. No runtime behavior change is intended.

Native verification pending.

## Startup and display paths — v20261204-0018

User confirmed all four builds passed at 0017 (a801e45). This pass recovers native startup and display routines and separates additional BIOS macro-stream operands where boundaries agree. Unresolved boundaries remain raw.

| Set | New bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 102 | 3246 |
| solarcnqp28 | 107 | 3293 |
| solarcnqp39 | 450 | 134 |
| solarcnq | 450 | 134 |

Native verification pending.

## BIOS macro stream recovery — v20261204-0019

User confirmed all four builds passed at 0018 (bcfea15). This pass separates additional BIOS macro commands, inline display operands and early prototype dispatch records. Stream layouts are accepted only when each opcode and operand count agrees with the original bytes; unresolved mixed boundaries remain raw.

| Set | New bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 79 | 3167 |
| solarcnqp28 | 67 | 3226 |
| solarcnqp39 | 81 | 53 |
| solarcnq | 81 | 53 |

Native verification pending.

## Display macro continuation — v20261204-0020

User confirmed all four builds passed at 0019 (54b2921). The remaining 32-byte display macro continuation at $2292-$22B1 in both late ROMs is now expressed as STRDIS, RCALL, SETB, COLSET and DISNUM commands with inline operands. The $22B2 byte is the subsequent XINTC command, previously rendered as LD (BC),A; its encoding is unchanged pending boundary label audit. The $2A2A region is referenced by native $36CB, not established as a UPI stream; its descriptor and pattern boundaries require additional analysis. $3835-$3836 remain unresolved.

Remaining raw bytes: solarcnqp 3167, solarcnqp28 3226, solarcnqp39 21, solarcnq 21. Native verification pending.

## Early prototype native recovery — v20261204-0021

User confirmed all four builds passed at 0020 (a272978). This pass targets early prototype native object routines, display code, lookup data and direct control-flow targets. The earliest prototype also contains repeated native byte sequences and interspersed address-marker records; those mixed regions remain explicit where their boundaries are not established.

| Set | Native instructions | New bytes | Remaining raw bytes |
|---|---:|---:|---:|
| solarcnqp | 318 | 685 | 2482 |
| solarcnqp28 | 934 | 2015 | 1211 |
| solarcnqp39 | 0 | 6 | 15 |
| solarcnq | 0 | 6 | 15 |

Native verification pending. Byte classification does not establish full semantic correctness.

## Prototype development records and exact ROM duplication — v20261204-0022

User confirmed all four builds passed at 0021 (1ccd190). Original ZIP members were decompressed and all raw bytes in all four sources compared against original ROM data: zero differences. In solarcnqp the regions $3A7F-$3ECE and $3FA6-$3FFF match the corresponding regions exactly $1000 bytes earlier, byte for byte (1,194 bytes total). The upper copies are retained as independent literal data, not assembled with ORG aliases or dependencies on other sources.

Embedded record format: one payload-length byte, two big-endian destination address bytes, then payload. At $3023, $32E5 and $35C0, successive records address contiguous ranges of the lower cartridge. Of 468 compared payload bytes, 463 matched destination bytes (158/162, 205/206, 100/100); four mismatches in the first comparison include a record crossing the inspected raw boundary. The format establishes development/load records, but the precise originating tool remains unidentified. The surrounding fragments and diagnostic message are preserved without claiming executable reachability. The early prototype's duplicated code and load records are distinct phenomena.

| Set | Bytes removed from address-only inventory | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 2000 | 482 |
| solarcnqp28 | 92 | 1119 |
| solarcnqp39 | 0 | 15 |
| solarcnq | 0 | 15 |

Some sound-adjacent records remain semantically unidentified despite being grouped as explicit data; byte-count classification is not complete RE. Native verification pending.

## Remaining executable recovery — v20261204-0023

User verified all four builds at 0022 (8ad2b24). This pass recovers additional native code, BIOS commands, display strings and lookup values. The late pattern at $2A2F has dimensions 2 bytes by 6 rows and is rendered inline. Boundary attempts that did not decode exactly were left raw.

| Set | New bytes | Remaining raw bytes |
|---|---:|---:|
| solarcnqp | 478 | 4 |
| solarcnqp28 | 951 | 168 |
| solarcnqp39 | 13 | 2 |
| solarcnq | 13 | 2 |

Native verification pending.

## Final address-only inventory and semantic naming — v20261204-0024

The 0023 baseline was delivered but the user did not explicitly report its native build result. This pass resolves remaining address-only byte records, including Prototype 28's macro stream and randomized player state, and corrects the split NEG boundary. Late ROMs now use functional names for many native entry points, and all sources use established sound RAM equates. The late descriptor is a five-byte native copy record (Magic control, destination word, source pattern word). The late $3835-$3836 pair and Prototype 28 $26F6-$26F8 triple remain explicitly unidentified; they are not claimed as understood. Address-only raw inventory is zero; semantic qualification is not complete. Native builds have not been executed in this environment.

| ROM | Corrections | Native labels renamed | Sound RAM references | Raw rows |
|---|---:|---:|---:|---:|
| solarcnqp | 1 | 0 | 0 | 0 |
| solarcnqp28 | 9 | 0 | 0 | 0 |
| solarcnqp39 | 4 | 230 | 0 | 0 |
| solarcnq | 4 | 230 | 0 | 0 |

## BIOS event dispatch audit — v20261204-0025

User confirmed 0024 native builds passed. Original HVGLIB.H SENTRY event codes and DOIT dispatch encoding were used to review the seven main/secondary tables in all four sources. Event bytes remain explicit hexadecimal with English comments, handler destinations are symbolic, and ENDx retains the original DNA terminator. The late secondary table at $2681 was incorrectly split into native instructions and raw data; it is now three event entries. Prototype 28 trigger handlers at $2F97-$2FE6 were embedded in a movement lookup DB region; these are now native instructions. The actual event handlers were retained, including counter/semaphore jumps. Original SYSTEM/SYSSUK macros were applied to exact RST $38 plus standalone BIOS service bytes, and port names and sound RAM equates replace numerical operands where established. Native verification pending; this targeted audit does not certify every instruction boundary in the ROM.

| ROM | Events | Source corrections | BIOS macros | Port refs | Sound RAM refs |
|---|---:|---:|---:|---:|---:|
| solarcnqp | 17 | 4 | 26 | 17 | 12 |
| solarcnqp28 | 19 | 5 | 30 | 21 | 15 |
| solarcnqp39 | 22 | 5 | 41 | 29 | 16 |
| solarcnq | 22 | 5 | 41 | 29 | 16 |
