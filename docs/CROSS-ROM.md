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

## v20261204-0008 — object routines

| Production | ROM | Local | Bytes | Routine |
|---|---|---|---:|---|
| $274A | solarcnqp | $22B4 | 8 | DIVIDE_BY_50 |
| $2781 | solarcnqp | $24CF | 40 | OBJECT_UPDATE_COORDINATES |
| $3697 | solarcnqp | $2EA5 | 8 | DECREMENT_RECORD_COUNT |
| $274A | solarcnqp28 | $2439 | 8 | DIVIDE_BY_50 |
| $2781 | solarcnqp28 | $265A | 40 | OBJECT_UPDATE_COORDINATES |
| $3308 | solarcnqp28 | $3069 | 11 | OBJECT_RESTORE_FLAGS |
| $334B | solarcnqp28 | $30AC | 20 | OBJECT_SET_MAGIC_POINTER |
| $3445 | solarcnqp28 | $3168 | 28 | OBJECT_COMPARE_COORDINATES |
| $369F | solarcnqp28 | $3398 | 34 | REFRESH_RECORD_FLAGS |
| $26D3 | solarcnqp39 | $26D3 | 10 | OBJECT_INDEX_DISPATCH |
| $26FD | solarcnqp39 | $26FD | 77 | OBJECT_INIT_SLOT |
| $274A | solarcnqp39 | $274A | 8 | DIVIDE_BY_50 |
| $2752 | solarcnqp39 | $2752 | 47 | OBJECT_ALLOCATE_SLOT |
| $2781 | solarcnqp39 | $2781 | 40 | OBJECT_UPDATE_COORDINATES |
| $27A9 | solarcnqp39 | $27A9 | 26 | OBJECT_WRITE_DESCRIPTOR |
| $27C3 | solarcnqp39 | $27C3 | 53 | UPDATE_VIDEO_PATTERN |
| $27F8 | solarcnqp39 | $27F8 | 6 | UPDATE_COLOR_STATE |
| $27FE | solarcnqp39 | $27FE | 48 | OBJECT_ALLOCATE_SECOND_SLOT |
| $3308 | solarcnqp39 | $3308 | 11 | OBJECT_RESTORE_FLAGS |
| $3323 | solarcnqp39 | $3323 | 40 | OBJECT_REFRESH_FLAGS |
| $334B | solarcnqp39 | $334B | 20 | OBJECT_SET_MAGIC_POINTER |
| $335F | solarcnqp39 | $335F | 19 | OBJECT_SCAN_EIGHT |
| $3445 | solarcnqp39 | $3445 | 28 | OBJECT_COMPARE_COORDINATES |
| $3697 | solarcnqp39 | $3697 | 8 | DECREMENT_RECORD_COUNT |
| $369F | solarcnqp39 | $369F | 34 | REFRESH_RECORD_FLAGS |
| $26D3 | solarcnq | $26D3 | 10 | OBJECT_INDEX_DISPATCH |
| $26FD | solarcnq | $26FD | 77 | OBJECT_INIT_SLOT |
| $274A | solarcnq | $274A | 8 | DIVIDE_BY_50 |
| $2752 | solarcnq | $2752 | 47 | OBJECT_ALLOCATE_SLOT |
| $2781 | solarcnq | $2781 | 40 | OBJECT_UPDATE_COORDINATES |
| $27A9 | solarcnq | $27A9 | 26 | OBJECT_WRITE_DESCRIPTOR |
| $27C3 | solarcnq | $27C3 | 53 | UPDATE_VIDEO_PATTERN |
| $27F8 | solarcnq | $27F8 | 6 | UPDATE_COLOR_STATE |
| $27FE | solarcnq | $27FE | 48 | OBJECT_ALLOCATE_SECOND_SLOT |
| $3308 | solarcnq | $3308 | 11 | OBJECT_RESTORE_FLAGS |
| $3323 | solarcnq | $3323 | 40 | OBJECT_REFRESH_FLAGS |
| $334B | solarcnq | $334B | 20 | OBJECT_SET_MAGIC_POINTER |
| $335F | solarcnq | $335F | 19 | OBJECT_SCAN_EIGHT |
| $3445 | solarcnq | $3445 | 28 | OBJECT_COMPARE_COORDINATES |
| $3697 | solarcnq | $3697 | 8 | DECREMENT_RECORD_COUNT |
| $369F | solarcnq | $369F | 34 | REFRESH_RECORD_FLAGS |

Unique relocation-compatible instruction matches are candidates for equivalent semantics, not proof of identical external callees. Original absolute operands are retained.

## v20261204-0009 — movement and rendering

| Production | ROM | Local | Bytes | Routine |
|---|---|---|---:|---|
| $37C1 | solarcnqp | $2FAA | 34 | UPDATE_PATTERN_FLAGS |
| $37C1 | solarcnqp28 | $3490 | 34 | UPDATE_PATTERN_FLAGS |
| $36F5 | solarcnqp39 | $36F5 | 204 | UPDATE_RELATIVE_OBJECT |
| $37C1 | solarcnqp39 | $37C1 | 34 | UPDATE_PATTERN_FLAGS |
| $37E3 | solarcnqp39 | $37E3 | 58 | SELECT_PATTERN_RENDER_MODE |
| $36F5 | solarcnq | $36F5 | 204 | UPDATE_RELATIVE_OBJECT |
| $37C1 | solarcnq | $37C1 | 34 | UPDATE_PATTERN_FLAGS |
| $37E3 | solarcnq | $37E3 | 58 | SELECT_PATTERN_RENDER_MODE |

## v20261204-0010 — gameplay routines

| Production | ROM | Local | Bytes | Routine |
|---|---|---|---:|---|
| $282E | solarcnqp39 | $282E | 59 | CHECK_OBJECT_SPACING |
| $2869 | solarcnqp39 | $2869 | 257 | UPDATE_TRACKING_OBJECT |
| $315E | solarcnqp39 | $315E | 77 | INITIALIZE_PLAYER_STATE |
| $31E3 | solarcnqp39 | $31E3 | 8 | MAKE_BIT_MASK |
| $31EB | solarcnqp39 | $31EB | 6 | READ_PLAYER_FLAGS |
| $31F1 | solarcnqp39 | $31F1 | 57 | INITIALIZE_VIDEO_ROWS |
| $3232 | solarcnqp39 | $3232 | 77 | INITIALIZE_INDEXED_RECORD |
| $328F | solarcnqp39 | $328F | 49 | SCAN_OBJECT_RECORDS |
| $3372 | solarcnqp39 | $3372 | 83 | UPDATE_PATTERN_OBJECT |
| $33C5 | solarcnqp39 | $33C5 | 128 | UPDATE_OBJECT_GROUPS |
| $355D | solarcnqp39 | $355D | 109 | INITIALIZE_MOVING_RECORDS |
| $282E | solarcnq | $282E | 59 | CHECK_OBJECT_SPACING |
| $2869 | solarcnq | $2869 | 257 | UPDATE_TRACKING_OBJECT |
| $315E | solarcnq | $315E | 77 | INITIALIZE_PLAYER_STATE |
| $31E3 | solarcnq | $31E3 | 8 | MAKE_BIT_MASK |
| $31EB | solarcnq | $31EB | 6 | READ_PLAYER_FLAGS |
| $31F1 | solarcnq | $31F1 | 57 | INITIALIZE_VIDEO_ROWS |
| $3232 | solarcnq | $3232 | 77 | INITIALIZE_INDEXED_RECORD |
| $328F | solarcnq | $328F | 49 | SCAN_OBJECT_RECORDS |
| $3372 | solarcnq | $3372 | 83 | UPDATE_PATTERN_OBJECT |
| $33C5 | solarcnq | $33C5 | 128 | UPDATE_OBJECT_GROUPS |
| $355D | solarcnq | $355D | 109 | INITIALIZE_MOVING_RECORDS |

## v20261204-0014 — native gameplay paths

| Production | ROM | Local | Bytes | Routine |
|---|---|---|---:|---|
| $2314 | solarcnqp39 | $2314 | 44 | GAME_EVENT_LOOP |
| $2348 | solarcnqp39 | $2348 | 215 | UPDATE_PRIMARY_OBJECT |
| $241F | solarcnqp39 | $241F | 11 | READ_OBJECT_DIRECTION |
| $243C | solarcnqp39 | $243C | 11 | READ_OBJECT_PATTERN_POINTER |
| $2463 | solarcnqp39 | $2463 | 277 | UPDATE_TRACKED_OBJECT_PAIR |
| $2630 | solarcnqp39 | $2630 | 29 | ADVANCE_PLAYER |
| $2657 | solarcnqp39 | $2657 | 44 | UPDATE_GAME_STATE_FLAGS |
| $2B38 | solarcnqp39 | $2B38 | 47 | ALLOCATE_SECONDARY_OBJECT |
| $2B67 | solarcnqp39 | $2B67 | 215 | UPDATE_SECONDARY_OBJECT_PAIR |
| $2C6C | solarcnqp39 | $2C6C | 25 | SCALE_OBJECT_DELTA |
| $2CA8 | solarcnqp39 | $2CA8 | 131 | CHECK_OBJECT_INTERACTION |
| $2DBC | solarcnqp39 | $2DBC | 13 | READ_SELECTION_NIBBLE |
| $2DC9 | solarcnqp39 | $2DC9 | 67 | RESET_PLAYER_OBJECT |
| $2E39 | solarcnqp39 | $2E39 | 199 | UPDATE_PLAYER_OBJECT_STATE |
| $2F00 | solarcnqp39 | $2F00 | 273 | CALCULATE_PLAYER_MOVEMENT |
| $2314 | solarcnq | $2314 | 44 | GAME_EVENT_LOOP |
| $2348 | solarcnq | $2348 | 215 | UPDATE_PRIMARY_OBJECT |
| $241F | solarcnq | $241F | 11 | READ_OBJECT_DIRECTION |
| $243C | solarcnq | $243C | 11 | READ_OBJECT_PATTERN_POINTER |
| $2463 | solarcnq | $2463 | 277 | UPDATE_TRACKED_OBJECT_PAIR |
| $2630 | solarcnq | $2630 | 29 | ADVANCE_PLAYER |
| $2657 | solarcnq | $2657 | 44 | UPDATE_GAME_STATE_FLAGS |
| $2B38 | solarcnq | $2B38 | 47 | ALLOCATE_SECONDARY_OBJECT |
| $2B67 | solarcnq | $2B67 | 215 | UPDATE_SECONDARY_OBJECT_PAIR |
| $2C6C | solarcnq | $2C6C | 25 | SCALE_OBJECT_DELTA |
| $2CA8 | solarcnq | $2CA8 | 131 | CHECK_OBJECT_INTERACTION |
| $2DBC | solarcnq | $2DBC | 13 | READ_SELECTION_NIBBLE |
| $2DC9 | solarcnq | $2DC9 | 67 | RESET_PLAYER_OBJECT |
| $2E39 | solarcnq | $2E39 | 199 | UPDATE_PLAYER_OBJECT_STATE |
| $2F00 | solarcnq | $2F00 | 273 | CALCULATE_PLAYER_MOVEMENT |
