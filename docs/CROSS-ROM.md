# Solar Conqueror Cross-ROM Equivalence

Revision v20261204-0006

Exact comparisons of address-annotated raw regions at the previous revision found 7122 of 7122 production raw bytes also present at the same addresses in Prototype 39. Earlier revisions contain relocated exact runs; they are not assumed equivalent beyond verified boundaries. Full-ROM similarity is not inferred from the raw-byte subset.

The following regions were classified from production and transferred to exact matches. The code remains in each independent ASM, not in a shared source file. Numeric absolute operands are preserved unless a local label resolves to the same address.

| Production address | ROM set | Local address | Bytes | Region |
|---|---|---|---:|---|
| $36C1 | solarcnqp | $2ECF | 52 | COPY_PATTERN_ROWS_2ECF |
| $36C1 | solarcnqp | $3ECF | 52 | COPY_PATTERN_ROWS_3ECF |
| $3D12 | solarcnqp | $3100 | 76 | BITMAP_BYTES_3D12 |
| $35CB | solarcnqp28 | $32BF | 34 | SIGNED_SCALE_HELPER |
| $36C1 | solarcnqp28 | $33BA | 52 | COPY_PATTERN_ROWS |
| $3D12 | solarcnqp28 | $3860 | 76 | BITMAP_BYTES_3D12 |
| $20D1 | solarcnqp39 | $20D1 | 9 | SET_VIDEO_TIMING_A |
| $20DA | solarcnqp39 | $20DA | 9 | SET_VIDEO_TIMING_B |
| $20E3 | solarcnqp39 | $20E3 | 9 | SET_VIDEO_TIMING_C |
| $20EC | solarcnqp39 | $20EC | 25 | IRQ_SAVE_CONTEXT |
| $2105 | solarcnqp39 | $2105 | 24 | IRQ_MAIN |
| $211D | solarcnqp39 | $211D | 18 | IRQ_SECONDARY |
| $212F | solarcnqp39 | $212F | 12 | UPDATE_COLOR_IF_ENABLED |
| $213B | solarcnqp39 | $213B | 68 | PERIODIC_STATE_UPDATE |
| $217F | solarcnqp39 | $217F | 198 | FRAME_SERVICE |
| $26DD | solarcnqp39 | $26DD | 8 | OBJECT_DISPATCH_TABLE |
| $26E5 | solarcnqp39 | $26E5 | 18 | OBJECT_TEST_STATE |
| $26F7 | solarcnqp39 | $26F7 | 6 | OBJECT_SET_PENDING |
| $30DE | solarcnqp39 | $30DE | 4 | READ_RANDOM |
| $30E2 | solarcnqp39 | $30E2 | 32 | DISPLAY_PLAYER_RECORDS |
| $3102 | solarcnqp39 | $3102 | 20 | DISPLAY_CHARACTER_SEQUENCE |
| $3116 | solarcnqp39 | $3116 | 37 | UPDATE_SCORE |
| $313B | solarcnqp39 | $313B | 11 | READ_INDEXED_PLAYER_BYTE |
| $3146 | solarcnqp39 | $3146 | 5 | READ_PLAYER_COUNT_BYTE |
| $35CB | solarcnqp39 | $35CB | 34 | SIGNED_SCALE_HELPER |
| $36C1 | solarcnqp39 | $36C1 | 52 | COPY_PATTERN_ROWS |
| $3D12 | solarcnqp39 | $3D12 | 76 | BITMAP_BYTES_3D12 |
| $20D1 | solarcnq | $20D1 | 9 | SET_VIDEO_TIMING_A |
| $20DA | solarcnq | $20DA | 9 | SET_VIDEO_TIMING_B |
| $20E3 | solarcnq | $20E3 | 9 | SET_VIDEO_TIMING_C |
| $20EC | solarcnq | $20EC | 25 | IRQ_SAVE_CONTEXT |
| $2105 | solarcnq | $2105 | 24 | IRQ_MAIN |
| $211D | solarcnq | $211D | 18 | IRQ_SECONDARY |
| $212F | solarcnq | $212F | 12 | UPDATE_COLOR_IF_ENABLED |
| $213B | solarcnq | $213B | 68 | PERIODIC_STATE_UPDATE |
| $217F | solarcnq | $217F | 198 | FRAME_SERVICE |
| $26DD | solarcnq | $26DD | 8 | OBJECT_DISPATCH_TABLE |
| $26E5 | solarcnq | $26E5 | 18 | OBJECT_TEST_STATE |
| $26F7 | solarcnq | $26F7 | 6 | OBJECT_SET_PENDING |
| $30DE | solarcnq | $30DE | 4 | READ_RANDOM |
| $30E2 | solarcnq | $30E2 | 32 | DISPLAY_PLAYER_RECORDS |
| $3102 | solarcnq | $3102 | 20 | DISPLAY_CHARACTER_SEQUENCE |
| $3116 | solarcnq | $3116 | 37 | UPDATE_SCORE |
| $313B | solarcnq | $313B | 11 | READ_INDEXED_PLAYER_BYTE |
| $3146 | solarcnq | $3146 | 5 | READ_PLAYER_COUNT_BYTE |
| $35CB | solarcnq | $35CB | 34 | SIGNED_SCALE_HELPER |
| $36C1 | solarcnq | $36C1 | 52 | COPY_PATTERN_ROWS |
| $3D12 | solarcnq | $3D12 | 76 | BITMAP_BYTES_3D12 |

Relocation-aware matching of modified absolute targets remains a separate RE pass. Identical byte sequences alone do not establish runtime reachability; executable boundaries are selected from native entry and control-flow evidence.
