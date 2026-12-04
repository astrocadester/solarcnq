# Solar Conqueror Runtime Scan

Revision: v20261204-0003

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
