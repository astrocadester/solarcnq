# Solar Conqueror Runtime Scan

Revision: v20261204-0002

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
