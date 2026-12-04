# Solar Conqueror Runtime Scan

Revision: v20261204-0001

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
