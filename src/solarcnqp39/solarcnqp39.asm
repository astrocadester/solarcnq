;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE 39 CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3EA5
; Original   : solarcnqp39.bin — SHA-1 eba87f0296ff0759eb25a094ea98fd05d9eb91b6
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0009
;
; Native Z80 instructions, named routines, sound command records and ROM data.
; Unclassified byte records retain original addresses for further RE.
;*******************************************************************************
        INCLUDE "HVGLIB.H"

; Original sound RAM addresses; no storage allocated.
RAM_SOUND_EVENTS_HIGH             EQU $4F42
RAM_SOUND_STREAM                  EQU $4F44
RAM_SOUND_SAVED_STREAM            EQU $4F46
RAM_SOUND_PRIORITY                EQU $4F48
RAM_SOUND_AUX_COUNTDOWN           EQU $4F49
RAM_SOUND_COUNTDOWN               EQU $4F4A
RAM_SOUND_MODULATOR_1             EQU $4F4B
RAM_SOUND_MODULATOR_2             EQU $4F53

; Sound command vocabulary for this cartridge revision.
SND_PORT_10                       EQU $00
SND_PORT_11                       EQU $01
SND_PORT_12                       EQU $02
SND_PORT_13                       EQU $03
SND_PORT_14                       EQU $04
SND_PORT_15                       EQU $05
SND_PORT_16                       EQU $06
SND_PORT_17                       EQU $07
SND_WRITE_BLOCK                   EQU $08
SND_CLEAR_PORTS                   EQU $09
SND_MODULATOR_1                   EQU $0A
SND_MODULATOR_2                   EQU $0B
SND_AUX_COUNTDOWN                 EQU $0C
SND_YIELD                         EQU $0D
SND_END                           EQU $0E
SND_JUMP                          EQU $0F

        ORG $2000

; ===========================================================================
; Cartridge startup metadata and restart vectors
; ===========================================================================

CART_HEADER:
        DB $55,$18,$02,$C1,$20,$20,$20

RST08_VECTOR:
        JP RST08_RANDOM_2BIT
RST10_VECTOR:
        JP RST10_READ_PLAYER_STATE
RST18_VECTOR:
        JP RST18_READ_STATE
RST20_VECTOR:
        JP RST20_INDEX_ADDRESS
RST28_VECTOR:
        JP READ_RANDOM
RST30_VECTOR:
        JP UPDATE_SCORE

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:
        DB $00,$EC,$20,$05,$21,$1D,$21,$FF,$1B,$00,$4F,$B0,$00,$00,$11,$C1 ; $2019
        DB $20,$FF,$4D,$A9,$20,$01,$F3,$4F,$7E,$3D,$FE,$04,$30,$F3,$FF,$4D ; $2029
        DB $B6,$20,$01,$2F,$4F,$3A,$F3,$4F,$47,$7E,$A7,$28,$F1,$23,$77,$10 ; $2039
        DB $FC,$FF,$35,$38,$20,$05,$B6,$20,$FF,$35,$30,$30,$45,$B4,$20,$FF ; $2049
        DB $35,$40,$20,$2C,$57,$35,$3E,$31,$08,$16,$30,$21,$2B,$4F,$3A,$F3 ; $2059
        DB $4F,$47,$0E,$09,$C5,$E5,$1E,$00,$21,$14,$2B,$FF,$34,$1E,$38,$08 ; $2069
        DB $FF,$32,$3C,$08,$06,$01,$E1,$E5,$1E,$58,$FF,$4E,$7E,$A7,$20,$06 ; $2079
        DB $1E,$58,$FF,$36,$18,$F2,$35,$E1,$C1,$23,$7A,$C6,$08,$57,$10,$D4 ; $2089
        DB $FF,$51,$2D,$F3,$3E,$20,$ED,$47,$3E,$01,$32,$2F,$4F,$C3,$45,$22 ; $2099

TEXT_NUMBER_OF_PLAYERS:
        DB "# OF PLAYERS",0

TEXT_NUMBER_OF_SHIPS:
        DB "# OF SHIPS",0

TEXT_GAME_TITLE:
        DB "SOLAR CONQUERER",0

; ===========================================================================
; Write video timing values $1A and $B6.
; ===========================================================================

SET_VIDEO_TIMING_A:
        LD A,$1A
        OUT ($0D),A
        LD A,$B6
        OUT ($0F),A
        RET

; ===========================================================================
; Write video timing values $1C and $90.
; ===========================================================================

SET_VIDEO_TIMING_B:
        LD A,$1C
        OUT ($0D),A
        LD A,$90
        OUT ($0F),A
        RET

; ===========================================================================
; Write video timing values $1E and $C8.
; ===========================================================================

SET_VIDEO_TIMING_C:
        LD A,$1E
        OUT ($0D),A
        LD A,$C8
        OUT ($0F),A
        RET

; ===========================================================================
; Save both register banks, call the frame service and restore context.
; ===========================================================================

IRQ_SAVE_CONTEXT:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        EX AF,AF'
        PUSH AF
        EXX
        PUSH BC
        PUSH DE
        PUSH HL
        CALL NATIVE_21EE

NATIVE_20F9:
        POP HL
        POP DE
        POP BC
        EXX
        POP AF
        EX AF,AF'
        POP HL
        POP DE
        POP BC
        POP AF
        EI
        RET

; ===========================================================================
; Save context, configure interrupt control and call the frame update.
; ===========================================================================

IRQ_MAIN:
        PUSH AF
        PUSH BC
        PUSH DE
        PUSH HL
        EX AF,AF'
        PUSH AF
        EXX
        PUSH BC
        PUSH DE
        PUSH HL
        LD A,$80
        OUT ($09),A
        CALL SET_VIDEO_TIMING_C
        EI
        CALL FRAME_SERVICE
        JP NATIVE_20F9

; ===========================================================================
; Save selected registers and service the secondary interrupt.
; ===========================================================================

IRQ_SECONDARY:
        PUSH AF
        PUSH HL
        PUSH BC
        LD A,$AC
        OUT ($09),A
        CALL UPDATE_COLOR_IF_ENABLED
        CALL SET_VIDEO_TIMING_B
        POP BC
        POP HL
        POP AF
        EI
        RET

; ===========================================================================
; Write the cached color when the state flag permits.
; ===========================================================================

UPDATE_COLOR_IF_ENABLED:
        LD A,($4F24)
        BIT 1,A
        RET Z
        LD A,($4F10)
        OUT ($04),A
        RET

; ===========================================================================
; Update a timed state, control flags, Magic register and two video bytes.
; ===========================================================================

PERIODIC_STATE_UPDATE:
        LD A,($4FEB)
        AND $07
        RET NZ
        LD HL,$4F24
        BIT 1,(HL)
        RET NZ
        LD DE,$4F11
        LD A,(DE)
        CP $50
        JR C,NATIVE_2157
        SET 1,(HL)
        LD A,$02
        LD ($4FDC),A
        RET

NATIVE_2157:
        CP $3C
        LD A,$04
        JR C,NATIVE_2161
        SET 2,(HL)
        LD A,$08

NATIVE_2161:
        OUT ($19),A
        LD A,(DE)
        AND $03
        OR $28
        OUT ($0C),A
        EX DE,HL
        LD A,(HL)
        INC (HL)
        SRL A
        SRL A
        ADD A,$52
        LD L,A
        LD H,$0D
        LD A,$88
        LD (HL),A
        LD BC,$0028
        ADD HL,BC
        LD (HL),A
        RET

; ===========================================================================
; Dispatch updates for the active frame path and sound scheduler.
; ===========================================================================

FRAME_SERVICE:
        CALL PERIODIC_STATE_UPDATE
        LD A,($4FEB)
        RRA
        JR C,NATIVE_21BB
        LD HL,$4DC9
        CALL $3697
        LD HL,$4DF3
        CALL $3697
        LD HL,$4E1D
        CALL $3697
        LD HL,$4E47
        CALL $3697
        LD HL,$4E71
        CALL $3697
        LD HL,$4E9B
        CALL $3697
        LD HL,$4EC5
        CALL $3697
        LD HL,$4EEF
        CALL $3697
        JP NATIVE_223F

NATIVE_21BB:
        LD HL,$4DDE
        CALL $3697
        LD HL,$4E08
        CALL $3697
        LD HL,$4E32
        CALL $3697
        LD HL,$4E5C
        CALL $3697
        LD HL,$4E86
        CALL $3697
        LD HL,$4EB0
        CALL $3697
        LD HL,$4EDA
        CALL $3697
        LD HL,$4F04
        CALL $3697
        JP NATIVE_223F

NATIVE_21EE:
        LD HL,$4E3E
        CALL $3697
        CALL $32B1
        LD A,($4FEB)
        RRA
        JR C,NATIVE_2218
        LD HL,$4EB1
        CALL $3697
        LD HL,$4ED3
        CALL $3697
        LD HL,$4F01
        CALL $37C1
        LD HL,$4F0C
        CALL $3697
        JP NATIVE_2239

NATIVE_2218:
        CALL $3044
        LD HL,$4EA0
        CALL $3697
        LD HL,$4EF5
        CALL $3697
        LD HL,$4EC2
        CALL $3697
        LD HL,$4EE4
        CALL $3697
        LD HL,$4F18
        CALL $37C1

NATIVE_2239:
        CALL $32A2
        CALL $2D2B

NATIVE_223F:
        CALL $3E3C
        JP $0200
        DB $DF,$FF,$5D,$3B,$4F,$7E,$A7,$C2,$0C,$23,$EB,$DF,$FF,$5D,$2A,$4F ; $2245
        DB $3C,$27,$32,$2A,$4F,$77,$3C,$E6,$FE,$FE,$05,$38,$02,$3E,$04,$12 ; $2255
        DB $FF,$00,$17,$B0,$00,$08,$19,$40,$23,$05,$DA,$20,$05,$78,$2A,$1D ; $2265
        DB $00,$00,$A0,$58,$AA,$1D,$10,$08,$80,$40,$00,$35,$3C,$4B,$2C,$EE ; $2275
        DB $22,$1D,$28,$54,$3C,$04,$00,$1D,$64,$54,$14,$04,$FF,$35,$00,$10 ; $2285
        DB $06,$F4,$22,$35,$98,$10,$0E,$00,$23,$05,$C3,$27,$05,$E2,$30,$7B ; $2295
        DB $01,$42,$4F,$19,$91,$25,$37,$00,$4A,$4E,$81,$2F,$4F,$02,$D7,$11 ; $22A5
        DB $84,$4A,$01,$6C,$82,$FF,$36,$3E,$A2,$D3,$00,$3E,$D1,$D3,$01,$CD ; $22B5
        DB $F8,$27,$FB,$FF,$43,$40,$23,$FF,$45,$81,$26,$CD,$DB,$22,$CD,$39 ; $22C5
        DB $3E,$CD,$5E,$35,$18,$E9,$CD,$E5,$22,$C8,$21,$DE,$4F,$CB,$FE,$C9 ; $22D5
        DB $DF,$C6,$0F,$4F,$ED,$78,$CB,$67,$C9,$53,$50,$45,$45,$44,$00,$50 ; $22E5
        DB $13,$4C,$13,$41,$13,$59,$13,$45,$13,$52,$00,$53,$13,$59,$13,$53 ; $22F5
        DB $13,$54,$13,$45,$13,$4D,$00,$DF,$FF,$5D,$2A,$4F,$32,$2A,$4F,$FF ; $2305
        DB $07,$3D,$2A,$3E,$01,$CD,$C9,$2D,$FB,$CD,$F5,$2A,$CD,$5F,$33,$FF ; $2315
        DB $43,$40,$23,$FF,$45,$99,$25,$CD,$B9,$2E,$CD,$39,$3E,$CD,$67,$2B ; $2325
        DB $CD,$48,$23,$CD,$63,$24,$CD,$69,$28,$18,$DD,$00,$00,$00,$00,$00 ; $2335
        DB $00,$00,$00,$DD,$21,$9A,$4E,$DD,$46,$00,$CB,$78,$C8,$DD,$4E,$07 ; $2345
        DB $CB,$79,$C0,$CB,$70,$C2,$E3,$23,$CB,$68,$C2,$FD,$23,$CB,$59,$C2 ; $2355
        DB $FD,$23,$3A,$24,$4F,$1F,$DA,$F4,$23,$0E,$00,$78,$11,$00,$00,$E6 ; $2365
        DB $0C,$28,$08,$CD,$1F,$24,$CB,$58,$C4,$78,$25,$DD,$6E,$02,$DD,$66 ; $2375
        DB $03,$E7,$7C,$DD,$BE,$03,$28,$01,$0C,$D6,$06,$FE,$92,$30,$60,$DD ; $2385
        DB $75,$02,$DD,$74,$03,$CD,$1F,$24,$CB,$60,$C4,$78,$25,$DD,$6E,$04 ; $2395
        DB $DD,$66,$05,$E7,$7C,$DD,$BE,$05,$28,$01,$0C,$D6,$09,$FE,$48,$30 ; $23A5
        DB $3E,$DD,$75,$04,$DD,$74,$05,$0D,$F8,$DD,$34,$01,$DD,$5E,$03,$DD ; $23B5
        DB $56,$05,$78,$E6,$03,$DD,$CB,$00,$76,$21,$9E,$3D,$20,$0A,$21,$7E ; $23C5
        DB $3D,$47,$DD,$7E,$01,$E6,$0C,$B0,$01,$07,$00,$C3,$81,$27,$DD,$CB ; $23D5
        DB $07,$9E,$DD,$36,$06,$03,$DD,$34,$00,$DD,$CB,$00,$56,$28,$CD,$DD ; $23E5
        DB $36,$00,$00,$DD,$CB,$07,$FE,$C9,$21,$41,$4F,$CB,$D6,$78,$E6,$03 ; $23F5
        DB $FF,$5D,$5F,$24,$06,$00,$4F,$F7,$CD,$2A,$24,$CD,$31,$34,$CD,$3C ; $2405
        DB $24,$CD,$0C,$2E,$DD,$36,$00,$C0,$18,$A2,$78,$E6,$03,$FF,$5D,$4F ; $2415
        DB $24,$5F,$16,$00,$C9,$DD,$7E,$00,$E6,$03,$FF,$5B,$57,$24,$62,$6B ; $2425
        DB $DD,$4E,$03,$DD,$46,$05,$C9,$DD,$7E,$00,$E6,$03,$FF,$5B,$47,$24 ; $2435
        DB $18,$EC,$0E,$08,$10,$08,$12,$08,$14,$08,$40,$20,$10,$08,$9C,$9A ; $2445
        DB $98,$96,$08,$05,$0A,$07,$0C,$09,$0E,$0B,$10,$08,$06,$04,$DD,$21 ; $2455
        DB $CE,$4E,$CD,$6E,$24,$DD,$21,$DF,$4E,$DD,$46,$00,$DD,$4E,$06,$CB ; $2465
        DB $79,$C0,$CB,$78,$C8,$CB,$70,$C2,$3B,$25,$CB,$68,$C2,$56,$25,$CB ; $2475
        DB $59,$C2,$56,$25,$3A,$24,$4F,$1F,$DA,$4D,$25,$FD,$21,$38,$4E,$0E ; $2485
        DB $00,$D9,$FD,$7E,$02,$DD,$96,$02,$30,$02,$ED,$44,$57,$FD,$7E,$04 ; $2495
        DB $DD,$96,$04,$30,$02,$ED,$44,$67,$2E,$28,$5D,$CB,$3C,$28,$0C,$CB ; $24A5
        DB $3A,$20,$F8,$CB,$3D,$CB,$3C,$20,$FA,$18,$06,$CB,$3B,$CB,$3A,$20 ; $24B5
        DB $FA,$E5,$D9,$D1,$DD,$6E,$01,$DD,$66,$02,$FD,$7E,$02,$94,$DC,$78 ; $24C5
        DB $25,$C6,$04,$FE,$08,$38,$12,$E7,$7C,$FE,$A0,$30,$0C,$DD,$BE,$02 ; $24D5
        DB $28,$01,$0C,$DD,$75,$01,$DD,$74,$02,$D9,$D5,$D9,$D1,$DD,$6E,$03 ; $24E5
        DB $DD,$66,$04,$FD,$7E,$04,$94,$DC,$78,$25,$C6,$02,$FE,$04,$38,$14 ; $24F5
        DB $E7,$7C,$DD,$BE,$04,$28,$01,$0C,$D6,$08,$FE,$4E,$30,$06,$DD,$75 ; $2505
        DB $03,$DD,$74,$04,$0D,$F8,$CD,$3E,$2C,$DD,$7E,$00,$E6,$03,$DD,$5E ; $2515
        DB $02,$DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76,$21,$B6,$3D,$28,$03 ; $2525
        DB $21,$BE,$3D,$C3,$81,$27,$DD,$CB,$06,$9E,$DD,$36,$05,$04,$DD,$34 ; $2535
        DB $00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$06,$FE ; $2545
        DB $C9,$06,$10,$CD,$EF,$29,$CD,$BC,$2D,$21,$40,$4F,$CB,$E6,$CD,$4C ; $2555
        DB $2C,$CD,$80,$25,$CD,$31,$34,$CD,$8C,$25,$CD,$0C,$2E,$01,$09,$00 ; $2565
        DB $F7,$18,$A6,$7A,$2F,$57,$7B,$2F,$5F,$13,$C9,$11,$09,$06,$62,$6B ; $2575
        DB $DD,$4E,$02,$DD,$46,$04,$C9,$11,$0F,$08,$18,$F2,$5A,$7D,$F4,$00 ; $2585
        DB $5A,$7D,$F4,$00,$54,$32,$32,$55,$E8,$25,$56,$36,$32,$57,$EC,$25 ; $2595
        DB $58,$3A,$32,$59,$F0,$25,$5A,$3E,$32,$5B,$F4,$25,$4E,$60,$31,$51 ; $25A5
        DB $D3,$25,$48,$B1,$2C,$47,$A8,$2C,$06,$08,$26,$45,$8F,$26,$44,$57 ; $25B5
        DB $26,$43,$10,$2A,$0F,$45,$22,$50,$57,$26,$42,$71,$26,$C0,$FF,$11 ; $25C5
        DB $FE,$CD,$F5,$36,$3A,$D7,$4F,$A7,$C8,$F3,$FF,$37,$10,$00,$0C,$82 ; $25D5
        DB $D7,$4F,$C9,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E,$03,$18,$02,$1E ; $25E5
        DB $04,$DF,$BB,$C0,$21,$38,$4E,$7E,$E6,$A0,$FE,$80,$C0,$7E,$E6,$F0 ; $25F5
        DB $B0,$77,$C9,$CD,$46,$31,$A7,$20,$22,$FF,$00,$05,$78,$2A,$05,$CB ; $2605
        DB $2A,$05,$E2,$30,$35,$10,$20,$4C,$4D,$26,$35,$30,$40,$08,$14,$2B ; $2615
        DB $02,$DF,$F6,$30,$1E,$68,$FF,$32,$FF,$51,$00,$06,$04,$3A,$F3,$4F ; $2625
        DB $3C,$4F,$21,$2F,$4F,$34,$7E,$B9,$38,$02,$36,$01,$CD,$46,$31,$A7 ; $2635
        DB $C2,$45,$22,$10,$E8,$C3,$E6,$2A,$47,$41,$4D,$45,$20,$4F,$56,$45 ; $2645
        DB $52,$00,$21,$24,$4F,$CB,$F6,$F3,$CD,$44,$30,$21,$1E,$4F,$CB,$76 ; $2655
        DB $C8,$CB,$56,$CA,$C7,$34,$21,$DE,$4F,$CB,$F6,$C9,$3A,$1E,$4F,$CB ; $2665
        DB $77,$C0,$21,$23,$4F,$34,$3E,$15,$32,$D6,$4F,$C9,$08,$0C,$23,$10 ; $2675
        DB $0C,$23,$51,$8B,$26,$C0,$FF,$11,$80,$C9,$06,$00,$3A,$38,$4E,$E6 ; $2685
        DB $C0,$FE,$80,$C0,$3A,$1E,$4F,$CB,$77,$C0,$78,$FE,$0F,$C8,$3A,$CE ; $2695
        DB $4E,$21,$DF,$4E,$B6,$21,$F0,$4E,$B6,$21,$07,$4F,$B6,$17,$38,$1E ; $26A5
        DB $CD,$EB,$31,$A7,$20,$18,$21,$1E,$4F,$CB,$6E,$28,$11,$3A,$9A,$4E ; $26B5
        DB $21,$AC,$4E,$B6,$21,$BD,$4E,$B6,$17,$38,$27,$C3,$61,$34 ; $26C5

; ===========================================================================
; Select a native target using BIOS INDEXW and jump through HL.
; ===========================================================================

OBJECT_INDEX_DISPATCH:
        CALL $26F7
        RST $08
        RST $38
        DB INDEXW+1
        DW $26DD
        EX DE,HL
        JP (HL)

; ===========================================================================
; Four little-endian indexed native destinations.
; ===========================================================================

OBJECT_DISPATCH_TABLE:
        DW $27FF
        DW $2752
        DW $2B37
        DW $26FD

; ===========================================================================
; Test indexed record flags and mask the current state.
; ===========================================================================

OBJECT_TEST_STATE:
        SCF
        BIT 7,(IX+$00)
        RET Z
        ADD IX,DE
        BIT 7,(IX+$00)
        RET NZ
        LD A,($4F1E)
        AND C
        RET

; ===========================================================================
; Set the pending byte at $4FD9.
; ===========================================================================

OBJECT_SET_PENDING:
        LD A,$01
        LD ($4FD9),A
        RET

; ===========================================================================
; Initialize indexed object state and derive values from the current object.
; ===========================================================================

OBJECT_INIT_SLOT:
        SET 0,B
        LD A,($4F1E)
        BIT 6,A
        JP NZ,$2691
        LD IX,$4E9A
        BIT 7,(IX+$00)
        JP NZ,$2691
        LD HL,$4F41
        SET 1,(HL)
        RST $08
        LD D,A
        LD A,($4E3C)
        CP $2D
        LD A,$09
        JR NC,NATIVE_2726
        LD A,$48
        SET 4,D

NATIVE_2726:
        LD (IX+$05),A
        RST $38
        DB RANGED+1,$8C
        LD (IX+$03),A
        CALL DIVIDE_BY_50
        LD B,C
        LD A,($4E3A)
        CALL DIVIDE_BY_50
        LD A,C
        CP B
        LD A,$80
        JR Z,NATIVE_2745
        SET 3,A
        JR C,NATIVE_2745
        XOR $0C

NATIVE_2745:
        OR D
        LD (IX+$00),A
        RET

; ===========================================================================
; Repeated subtraction by 50.
; ===========================================================================

DIVIDE_BY_50:
        LD C,$FF

NATIVE_274C:
        INC C
        SUB $32
        JR NC,NATIVE_274C
        RET

; ===========================================================================
; Find and initialize a free indexed object record.
; ===========================================================================

OBJECT_ALLOCATE_SLOT:
        SET 1,B
        LD HL,$4F21
        LD A,(HL)
        AND A
        JP Z,$2691
        LD IX,$4ECE
        LD DE,$0011
        LD C,$08
        CALL $26E5
        JP NZ,$2691
        CALL $282E
        RET NC
        LD (IX+$04),B
        DEC (HL)
        LD (IX+$02),$93
        LD (IX+$00),$80
        LD HL,$4F40
        SET 3,(HL)
        RET

; ===========================================================================
; Update indexed coordinates and record flags.
; ===========================================================================

OBJECT_UPDATE_COORDINATES:
        PUSH HL
        POP IY
        PUSH IX
        POP HL
        ADD HL,BC
        PUSH HL
        BIT 4,(HL)
        JR NZ,NATIVE_2790
        LD C,$05
        ADD HL,BC

NATIVE_2790:
        PUSH HL
        PUSH IY
        POP HL
        LD C,A
        ADD HL,BC
        ADD HL,BC
        EX (SP),HL
        CALL NATIVE_27AA
        EX (SP),HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        POP HL
        INC HL
        LD (HL),E
        INC HL
        LD (HL),D
        POP HL
        SET 5,(HL)
        SET 7,(HL)

; ===========================================================================
; Write descriptor attributes and transformed coordinates.
; ===========================================================================

OBJECT_WRITE_DESCRIPTOR:
        RET

NATIVE_27AA:
        LD A,($4F24)
        BIT 2,A
        LD C,$20
        JR Z,NATIVE_27B5
        LD C,$10

NATIVE_27B5:
        LD A,E
        AND $03
        OR C
        INC HL
        LD (HL),A
        CALL $30AD
        INC HL
        LD (HL),E
        INC HL
        LD (HL),D
        RET

; ===========================================================================
; Update video bytes using a repeated row loop.
; ===========================================================================

UPDATE_VIDEO_PATTERN:
        LD HL,$411D
        LD C,$04

NATIVE_27C8:
        LD B,$08

NATIVE_27CA:
        PUSH HL
        EXX
        POP HL
        RST $28
        AND $0F
        INC A
        LD B,A
        LD DE,$0028

NATIVE_27D5:
        ADD HL,DE
        DJNZ NATIVE_27D5
        RST $08
        INC A
        LD B,A

NATIVE_27DB:
        RST $08
        JR Z,NATIVE_27DB

NATIVE_27DE:
        RLCA
        RLCA
        DJNZ NATIVE_27DE
        LD (HL),A
        EXX
        INC HL
        INC HL
        INC HL
        INC HL
        DJNZ NATIVE_27CA
        LD DE,$0261
        BIT 0,C
        JR Z,NATIVE_27F3
        DEC DE
        DEC DE

NATIVE_27F3:
        ADD HL,DE
        DEC C
        JR NZ,NATIVE_27C8
        RET

; ===========================================================================
; Mask and store the color state.
; ===========================================================================

UPDATE_COLOR_STATE:
        RST $28
        AND $F6
        LD ($4F10),A

; ===========================================================================
; Find a free record in a second object array.
; ===========================================================================

OBJECT_ALLOCATE_SECOND_SLOT:
        RET
        SET 2,B
        LD HL,$4F22
        LD A,(HL)
        AND A
        JP Z,$2691
        LD IX,$4EF0
        LD DE,$0017
        LD C,$80
        CALL $26E5
        JP NZ,$2691
        CALL $282E
        RET NC
        LD (IX+$04),B
        DEC (HL)
        LD HL,$4F42
        SET 4,(HL)
        LD (IX+$02),$93
        LD (IX+$00),$80
        RET
        DB $EF,$E6,$1F,$CB,$67,$06,$14,$28,$02,$06,$26,$80,$47,$0E,$82,$3A ; $282E
        DB $F0,$4E,$17,$30,$05,$3A,$F2,$4E,$B9,$D0,$3A,$07,$4F,$17,$30,$05 ; $283E
        DB $3A,$09,$4F,$B9,$D0,$3A,$CE,$4E,$17,$30,$05,$3A,$D0,$4E,$B9,$D0 ; $284E
        DB $3A,$DF,$4E,$17,$3F,$D8,$3A,$E1,$4E,$B9,$C9,$DD,$21,$F0,$4E,$CD ; $285E
        DB $74,$28,$DD,$21,$07,$4F,$DD,$CB,$11,$76,$C2,$CE,$29,$DD,$46,$00 ; $286E
        DB $DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8,$CB,$70,$C2,$50,$29,$CB,$68 ; $287E
        DB $C2,$6A,$29,$CB,$59,$C2,$6A,$29,$3A,$24,$4F,$1F,$DA,$61,$29,$FD ; $288E
        DB $21,$38,$4E,$0E,$00,$FD,$7E,$02,$DD,$96,$02,$30,$04,$ED,$44,$CB ; $289E
        DB $C1,$5F,$FD,$7E,$04,$DD,$96,$04,$30,$04,$ED,$44,$CB,$C9,$57,$BB ; $28AE
        DB $30,$01,$7B,$26,$04,$25,$D6,$28,$30,$FB,$7C,$07,$07,$47,$DD,$7E ; $28BE
        DB $00,$E6,$F3,$B0,$DD,$77,$00,$47,$7C,$FF,$5D,$CA,$29,$6F,$26,$00 ; $28CE
        DB $7A,$BB,$54,$5C,$EB,$38,$08,$CB,$49,$C4,$78,$25,$EB,$18,$05,$CB ; $28DE
        DB $41,$C4,$78,$25,$E5,$0E,$00,$DD,$6E,$01,$DD,$66,$02,$E7,$7C,$FE ; $28EE
        DB $04,$38,$10,$FE,$94,$30,$0C,$DD,$BE,$02,$28,$01,$0C,$DD,$75,$01 ; $28FE
        DB $DD,$74,$02,$D1,$DD,$6E,$03,$DD,$66,$04,$E7,$7C,$FE,$0C,$38,$10 ; $290E
        DB $FE,$51,$30,$0C,$DD,$BE,$04,$28,$01,$0C,$DD,$75,$03,$DD,$74,$04 ; $291E
        DB $0D,$F8,$CD,$3E,$2C,$DD,$7E,$00,$E6,$0F,$DD,$5E,$02,$DD,$56,$04 ; $292E
        DB $01,$06,$00,$DD,$CB,$00,$76,$21,$C6,$3D,$28,$03,$21,$E6,$3D,$C3 ; $293E
        DB $81,$27,$DD,$CB,$06,$9E,$DD,$36,$05,$04,$DD,$34,$00,$DD,$CB,$00 ; $294E
        DB $56,$28,$D2,$DD,$36,$00,$00,$DD,$CB,$06,$FE,$C9,$78,$1F,$1F,$E6 ; $295E
        DB $03,$FF,$5D,$95,$29,$4F,$06,$00,$F7,$06,$01,$CD,$EF,$29,$CD,$AB ; $296E
        DB $2D,$21,$41,$4F,$CB,$E6,$CD,$99,$29,$CD,$31,$34,$CD,$AD,$29,$CD ; $297E
        DB $0C,$2E,$CD,$4C,$2C,$18,$9E,$40,$30,$20,$10,$DD,$7E,$00,$1F,$1F ; $298E
        DB $E6,$03,$FF,$5B,$C2,$29,$62,$6B,$DD,$4E,$02,$DD,$46,$04,$C9,$DD ; $299E
        DB $7E,$00,$1F,$1F,$E6,$03,$FF,$5B,$BA,$29,$18,$EA,$0C,$08,$0E,$08 ; $29AE
        DB $10,$08,$12,$08,$06,$03,$08,$05,$0A,$07,$0C,$09,$08,$10,$18,$20 ; $29BE
        DB $DD,$CB,$11,$B6,$DD,$4E,$15,$DD,$46,$16,$21,$0D,$08,$11,$13,$08 ; $29CE
        DB $DD,$7E,$11,$CB,$6F,$28,$02,$1E,$1B,$CB,$67,$20,$01,$EB,$C3,$0C ; $29DE
        DB $2E,$CD,$EB,$31,$90,$77,$C0,$21,$1E,$4F,$CB,$6E,$20,$06,$3E,$10 ; $29EE
        DB $32,$D7,$4F,$C9,$AF,$32,$D7,$4F,$F3,$FF,$37,$10,$00,$00,$02,$D7 ; $29FE
        DB $4F,$C9,$21,$1E,$4F,$CB,$6E,$CB,$AE,$20,$02,$CB,$EE,$CD,$06,$2A ; $2A0E
        DB $21,$24,$4F,$CB,$DE,$21,$2A,$2A,$F3,$C3,$CB,$36,$20,$DE,$06,$2F ; $2A1E
        DB $2A,$02,$06,$0A,$AA,$2A,$AA,$AF,$FE,$AF,$FE,$2A,$AA,$0A,$AA,$05 ; $2A2E
        DB $78,$2A,$05,$D1,$20,$17,$B6,$2C,$08,$19,$91,$25,$05,$08,$2B,$05 ; $2A3E
        DB $83,$2A,$05,$E2,$30,$05,$0E,$2B,$05,$78,$2A,$05,$26,$31,$1D,$3F ; $2A4E
        DB $00,$07,$07,$AA,$37,$40,$00,$14,$01,$2F,$4F,$05,$6A,$2D,$7B,$10 ; $2A5E
        DB $1E,$4F,$7B,$10,$24,$4F,$05,$08,$2B,$08,$F3,$FF,$1B,$00,$40,$25 ; $2A6E
        DB $0F,$00,$C3,$36,$3E,$FF,$00,$35,$58,$16,$24,$14,$2B,$37,$90,$12 ; $2A7E
        DB $64,$01,$2F,$4F,$35,$28,$16,$2C,$22,$2B,$35,$30,$43,$2C,$1B,$2B ; $2A8E
        DB $35,$30,$2D,$28,$57,$35,$05,$DE,$2A,$02,$21,$2A,$4F,$11,$60,$29 ; $2A9E
        DB $01,$68,$82,$FF,$36,$DF,$FF,$5D,$3B,$4F,$11,$70,$3F,$01,$6C,$01 ; $2AAE
        DB $FF,$36,$CD,$46,$31,$11,$00,$12,$01,$6C,$82,$FF,$36,$DF,$47,$3E ; $2ABE
        DB $E0,$C6,$28,$10,$FC,$5F,$16,$00,$3E,$AA,$01,$18,$07,$FF,$1C,$C9 ; $2ACE
        DB $FF,$35,$18,$53,$24,$28,$2B,$C9,$3E,$7D,$D3,$07,$FF,$00,$05,$78 ; $2ADE
        DB $2A,$05,$E2,$30,$51,$78,$78,$21,$D8,$4F,$CB,$7E,$C8,$36,$99,$CD ; $2AEE
        DB $E5,$22,$C8,$36,$00,$21,$DE,$4F,$CB,$FE,$CD,$E5,$22,$20,$FB,$C9 ; $2AFE
        DB $CD,$E5,$22,$28,$FB,$C9,$50,$4C,$41,$59,$45,$52,$00,$50,$4C,$41 ; $2B0E
        DB $4E,$45,$54,$00,$53,$48,$49,$50,$53,$00,$28,$50,$55,$4C,$4C,$20 ; $2B1E
        DB $54,$52,$49,$47,$47,$45,$52,$29,$00,$CB,$D8,$3A,$1E,$4F,$CB,$6F ; $2B2E
        DB $C2,$91,$26,$DD,$21,$AC,$4E,$11,$11,$00,$0E,$01,$CD,$E5,$26,$C2 ; $2B3E
        DB $91,$26,$21,$42,$4F,$CB,$D6,$DD,$36,$04,$2D,$DD,$36,$02,$8C,$DD ; $2B4E
        DB $36,$00,$80,$DA,$A8,$2C,$C3,$B1,$2C,$DD,$21,$AC,$4E,$CD,$72,$2B ; $2B5E
        DB $DD,$21,$BD,$4E,$DD,$46,$00,$DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8 ; $2B6E
        DB $CB,$70,$C2,$09,$2C,$CB,$68,$C2,$24,$2C,$CB,$59,$C2,$24,$2C,$3A ; $2B7E
        DB $24,$4F,$1F,$DA,$1B,$2C,$0E,$00,$DD,$6E,$01,$DD,$66,$02,$7C,$CD ; $2B8E
        DB $6C,$2C,$19,$11,$80,$FF,$19,$7C,$FE,$A0,$30,$71,$DD,$BE,$02,$28 ; $2B9E
        DB $01,$0C,$DD,$75,$01,$DD,$74,$02,$D7,$FE,$07,$11,$40,$00,$38,$02 ; $2BAE
        DB $1E,$60,$DD,$7E,$00,$E6,$0C,$20,$01,$5A,$D6,$04,$CC,$78,$25,$DD ; $2BBE
        DB $6E,$03,$DD,$66,$04,$19,$7C,$DD,$BE,$04,$28,$01,$0C,$D6,$08,$FE ; $2BCE
        DB $4F,$30,$06,$DD,$75,$03,$DD,$74,$04,$0D,$F8,$CD,$3E,$2C,$DD,$7E ; $2BDE
        DB $00,$E6,$03,$DD,$5E,$02,$DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76 ; $2BEE
        DB $21,$A6,$3D,$28,$03,$21,$AE,$3D,$C3,$81,$27,$DD,$CB,$06,$9E,$DD ; $2BFE
        DB $36,$05,$04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00 ; $2C0E
        DB $00,$DD,$CB,$06,$FE,$C9,$21,$42,$4F,$CB,$DE,$CD,$4C,$2C,$CD,$57 ; $2C1E
        DB $2C,$CD,$31,$34,$CD,$64,$2C,$CD,$0C,$2E,$01,$05,$00,$F7,$18,$AE ; $2C2E
        DB $78,$E6,$FC,$4F,$78,$3C,$E6,$03,$B1,$DD,$77,$00,$47,$C9,$DD,$7E ; $2C3E
        DB $00,$E6,$F0,$F6,$40,$DD,$77,$00,$C9,$21,$10,$0D,$11,$08,$05,$DD ; $2C4E
        DB $4E,$02,$DD,$46,$04,$C9,$21,$12,$08,$11,$0E,$08,$18,$F1,$D9,$0F ; $2C5E
        DB $0F,$0F,$E6,$1F,$47,$CD,$C2,$30,$3D,$CB,$3F,$80,$FF,$5D,$85,$2C ; $2C6E
        DB $6F,$26,$00,$E5,$D9,$D1,$C9,$07,$07,$07,$07,$08,$08,$08,$08,$09 ; $2C7E
        DB $09,$09,$0A,$0A,$0B,$0B,$0C,$0C,$0D,$0E,$0F,$10,$11,$12,$13,$15 ; $2C8E
        DB $17,$19,$1C,$20,$24,$2A,$33,$40,$55,$80,$21,$DB,$4F,$FD,$21,$AC ; $2C9E
        DB $4E,$18,$07,$21,$DC,$4F,$FD,$21,$BD,$4E,$FD,$7E,$00,$E6,$C0,$FE ; $2CAE
        DB $80,$C0,$DD,$21,$38,$4E,$DD,$7E,$00,$E6,$C0,$FE,$80,$C0,$36,$01 ; $2CBE
        DB $0E,$00,$DD,$7E,$02,$FD,$BE,$02,$30,$10,$DD,$7E,$04,$FD,$96,$04 ; $2CCE
        DB $28,$08,$CB,$7B,$0E,$04,$38,$02,$0E,$08,$FD,$7E,$00,$E6,$F3,$B1 ; $2CDE
        DB $FD,$77,$00,$D7,$FE,$03,$D8,$FD,$7E,$02,$FE,$82,$D0,$FE,$10,$D8 ; $2CEE
        DB $DD,$BE,$02,$D8,$FD,$7E,$04,$DD,$96,$04,$C6,$0F,$FE,$1E,$D0,$CD ; $2CFE
        DB $8F,$32,$C0,$21,$40,$4F,$CB,$F6,$FD,$7E,$02,$D6,$04,$DD,$77,$01 ; $2D0E
        DB $FD,$7E,$04,$C6,$03,$DD,$77,$02,$DD,$36,$00,$8E,$C9,$21,$1F,$4F ; $2D1E
        DB $3A,$38,$4E,$4F,$1F,$1F,$CD,$39,$2D,$79,$23,$E6,$03,$20,$12,$7E ; $2D2E
        DB $A7,$C8,$FE,$01,$C8,$FE,$FF,$C8,$17,$3E,$01,$38,$02,$3E,$FF,$18 ; $2D3E
        DB $11,$3D,$7E,$17,$20,$07,$D4,$57,$2D,$3E,$FF,$18,$05,$DC,$5E,$2D ; $2D4E
        DB $3E,$01,$86,$FE,$21,$38,$03,$FE,$E0,$D8,$77,$C9,$21,$42,$40,$11 ; $2D5E
        DB $F8,$3C,$CD,$D8,$36,$21,$46,$40,$11,$04,$3D,$CD,$D8,$36,$21,$0C ; $2D6E
        DB $40,$11,$E8,$3C,$CD,$D8,$36,$CD,$46,$31,$1E,$20,$01,$04,$82,$F3 ; $2D7E
        DB $FF,$36,$C9,$D7,$01,$08,$C2,$11,$80,$02,$DD,$21,$0D,$02,$CD,$8D ; $2D8E
        DB $2D,$DF,$FF,$5D,$3B,$4F,$0E,$0C,$18,$E5,$CD,$BC,$2D,$CD,$EB,$31 ; $2D9E
        DB $1E,$70,$0E,$08,$E6,$0F,$F6,$30,$16,$00,$F3,$FF,$32,$C9,$CD,$EB ; $2DAE
        DB $31,$1F,$1F,$1F,$1F,$1E,$60,$0E,$0C,$18,$E9,$32,$D8,$4F,$FD,$21 ; $2DBE
        DB $38,$4E,$FD,$36,$02,$04,$FD,$36,$04,$0F,$FD,$36,$05,$02,$AF,$32 ; $2DCE
        DB $1F,$4F,$32,$20,$4F,$FD,$77,$00,$3A,$1E,$4F,$CB,$57,$20,$07,$FD ; $2DDE
        DB $36,$00,$A0,$CD,$AB,$31,$C3,$DF,$2F,$CD,$64,$2C,$18,$08,$CD,$AD ; $2DEE
        DB $29,$18,$03,$CD,$8C,$25,$DD,$7E,$00,$E6,$C0,$FE,$80,$C0,$FD,$21 ; $2DFE
        DB $38,$4E,$FD,$7E,$00,$E6,$C0,$FE,$80,$C0,$FD,$7E,$02,$91,$84,$BD ; $2E0E
        DB $D0,$FD,$7E,$04,$90,$82,$BB,$D0,$FD,$CB,$00,$F6,$FD,$36,$05,$08 ; $2E1E
        DB $21,$40,$4F,$CB,$D6,$21,$24,$4F,$CB,$C6,$C9,$FD,$CB,$07,$9E,$3A ; $2E2E
        DB $1E,$4F,$CB,$67,$C0,$FD,$7E,$02,$FE,$91,$30,$DC,$DD,$21,$9A,$4E ; $2E3E
        DB $CD,$3C,$24,$CD,$04,$2E,$DD,$21,$CE,$4E,$CD,$01,$2E,$DD,$21,$DF ; $2E4E
        DB $4E,$CD,$01,$2E,$DD,$21,$F0,$4E,$CD,$FC,$2D,$DD,$21,$07,$4F,$CD ; $2E5E
        DB $FC,$2D,$DD,$21,$AC,$4E,$CD,$F7,$2D,$DD,$21,$BD,$4E,$CD,$F7,$2D ; $2E6E
        DB $FD,$CB,$00,$76,$C8,$E1,$C9,$FD,$36,$06,$08,$FD,$35,$05,$F2,$DF ; $2E7E
        DB $2F,$FD,$36,$00,$00,$FD,$CB,$07,$FE,$CD,$02,$2A,$CD,$46,$31,$3D ; $2E8E
        DB $27,$77,$11,$DA,$4F,$3E,$02,$12,$CD,$EB,$31,$A7,$C0,$3E,$04,$12 ; $2E9E
        DB $3A,$1E,$4F,$CB,$6F,$CC,$1E,$2A,$C3,$65,$34,$FD,$21,$38,$4E,$FD ; $2EAE
        DB $CB,$07,$7E,$C0,$FD,$7E,$00,$E6,$A0,$FE,$80,$C0,$FD,$CB,$00,$76 ; $2EBE
        DB $20,$B5,$FD,$CB,$07,$5E,$C4,$39,$2E,$21,$00,$00,$54,$5D,$D9,$FD ; $2ECE
        DB $56,$04,$FD,$5E,$02,$21,$1E,$4F,$CB,$66,$28,$53,$7B,$D6,$03,$FE ; $2EDE
        DB $03,$30,$12,$7A,$D6,$0E,$FE,$03,$30,$0B,$CB,$56,$3E,$05,$20,$02 ; $2EEE
        DB $3E,$99,$C3,$C9,$2D,$7B,$D6,$04,$F5,$30,$02,$ED,$44,$5F,$7A,$D6 ; $2EFE
        DB $0F,$F5,$30,$02,$ED,$44,$67,$BB,$F5,$38,$02,$63,$5F,$7C,$A7,$28 ; $2F0E
        DB $0B,$AF,$6F,$57,$CD,$78,$25,$AF,$3C,$19,$38,$FC,$6F,$11,$00,$01 ; $2F1E
        DB $63,$F1,$30,$01,$EB,$F1,$D4,$78,$25,$F1,$D4,$36,$30,$18,$48,$7B ; $2F2E
        DB $FE,$08,$38,$44,$D6,$2D,$30,$02,$ED,$44,$BB,$30,$01,$7B,$CD,$6C ; $2F3E
        DB $2C,$D9,$3E,$A0,$FD,$96,$02,$4F,$3E,$2D,$FD,$96,$04,$F5,$30,$02 ; $2F4E
        DB $ED,$44,$47,$B9,$F5,$38,$02,$41,$4F,$5A,$78,$CB,$3F,$28,$10,$81 ; $2F5E
        DB $0E,$00,$0C,$90,$38,$FC,$41,$7D,$0E,$00,$0C,$90,$38,$FC,$59,$F1 ; $2F6E
        DB $38,$01,$EB,$F1,$DC,$78,$25,$D9,$0E,$00,$3A,$1F,$4F,$CD,$23,$30 ; $2F7E
        DB $D9,$E5,$D9,$D1,$19,$ED,$5B,$39,$4E,$19,$7C,$FE,$98,$30,$09,$FD ; $2F8E
        DB $BE,$02,$28,$01,$0C,$22,$39,$4E,$3A,$20,$4F,$CD,$23,$30,$D9,$D5 ; $2F9E
        DB $D9,$D1,$19,$ED,$5B,$3B,$4E,$19,$7C,$FE,$08,$38,$0D,$FE,$54,$30 ; $2FAE
        DB $09,$DD,$BE,$04,$28,$01,$0C,$22,$3B,$4E,$0D,$F8,$3A,$1E,$4F,$CB ; $2FBE
        DB $67,$20,$0E,$FD,$7E,$00,$E6,$0F,$28,$07,$FF,$5D,$18,$30,$FD,$77 ; $2FCE
        DB $05,$FD,$5E,$02,$FD,$56,$04,$FD,$7E,$05,$01,$07,$00,$21,$5E,$3D ; $2FDE
        DB $FD,$CB,$00,$76,$28,$16,$F5,$FF,$5D,$11,$30,$83,$FE,$8E,$30,$01 ; $2FEE
        DB $5F,$7E,$82,$FE,$51,$30,$01,$57,$F1,$21,$6E,$3D,$FD,$E5,$DD,$E1 ; $2FFE
        DB $C3,$81,$27,$FD,$FD,$FD,$FD,$FD,$FF,$01,$03,$00,$04,$00,$06,$07 ; $300E
        DB $05,$00,$02,$01,$03,$21,$1E,$4F,$CB,$66,$21,$00,$00,$C0,$A7,$C8 ; $301E
        DB $F2,$3C,$30,$ED,$44,$CD,$3C,$30,$EB,$CD,$78,$25,$EB,$C9,$11,$08 ; $302E
        DB $00,$19,$3D,$20,$FC,$C9,$21,$24,$4F,$7E,$E6,$F0,$C8,$17,$38,$43 ; $303E
        DB $17,$11,$40,$4F,$38,$2A,$17,$38,$43,$CB,$EE,$EB,$CB,$C6,$3E,$04 ; $304E
        DB $D3,$09,$3E,$20,$D3,$0C,$21,$68,$01,$11,$12,$3D,$0E,$13,$06,$04 ; $305E
        DB $1A,$13,$77,$23,$10,$FA,$D5,$11,$24,$00,$19,$D1,$0D,$20,$EF,$C9 ; $306E
        DB $7E,$E6,$0F,$77,$EB,$CB,$CE,$CD,$39,$3E,$21,$DE,$4F,$CB,$EE,$3E ; $307E
        DB $26,$18,$CD,$CB,$BE,$CB,$EE,$11,$5A,$7D,$18,$07,$CB,$AE,$CB,$FE ; $308E
        DB $11,$7D,$5A,$0E,$02,$28,$02,$0E,$06,$ED,$51,$0C,$ED,$59,$C9,$E5 ; $309E
        DB $CB,$3B,$CB,$3B,$26,$00,$6A,$54,$29,$29,$29,$E5,$29,$29,$19,$D1 ; $30AE
        DB $19,$EB,$E1,$C9,$D7,$FE,$09,$D8,$3E,$08,$C9 ; $30BE

; ===========================================================================
; Cartridge restart services
; ===========================================================================

RST08_RANDOM_2BIT:
        RST $28
        AND $03
        RET

RST10_READ_PLAYER_STATE:
        LD HL,$4F2A
        LD A,(HL)
        RET

RST18_READ_STATE:
        LD A,($4F2F)
        RET

RST20_INDEX_ADDRESS:
        LD A,($4F23)

NATIVE_30D9:
        ADD HL,DE
        DEC A
        JR NZ,NATIVE_30D9
        RET

; ===========================================================================
; Call BIOS RANGED with inline zero argument and return.
; ===========================================================================

READ_RANDOM:
        RST $38
        DB RANGED+1,$00
        RET

; ===========================================================================
; Iterate player records and call the display helper.
; ===========================================================================

DISPLAY_PLAYER_RECORDS:
        LD A,($4FF3)
        PUSH AF
        CALL DISPLAY_CHARACTER_SEQUENCE
        POP AF
        LD HL,$4F34
        LD DE,$0110
        LD BC,$C42C

NATIVE_30F3:
        CALL NATIVE_3130
        INC HL
        INC HL
        PUSH AF
        LD A,E
        ADD A,$18
        LD E,A
        POP AF
        DEC A
        JR NZ,NATIVE_30F3
        RET

; ===========================================================================
; Write characters using the BIOS CHRDIS register interface.
; ===========================================================================

DISPLAY_CHARACTER_SEQUENCE:
        LD B,A
        LD DE,$0008
        LD C,$24
        LD A,$31

NATIVE_310A:
        RST $38
        DB CHRDIS
        PUSH AF
        LD A,E
        ADD A,$20
        LD E,A
        POP AF
        INC A
        DJNZ NATIVE_310A
        RET

; ===========================================================================
; Update packed BCD bytes and display the result.
; ===========================================================================

UPDATE_SCORE:
        CALL NATIVE_313C
        ADD HL,DE
        LD A,C
        ADD A,(HL)
        DAA
        LD (HL),A
        INC HL
        LD A,B
        ADC A,(HL)
        DAA
        LD (HL),A
        CALL C,$314B
        CALL NATIVE_313C
        ADD HL,DE
        LD BC,$C408
        LD DE,$0148

NATIVE_3130:
        PUSH IX
        LD IX,$020D
        DI
        RST $38
        DB DISNUM
        POP IX

; ===========================================================================
; Read the indexed byte from the player state.
; ===========================================================================

READ_INDEXED_PLAYER_BYTE:
        RET

NATIVE_313C:
        LD HL,$4F32

NATIVE_313F:
        RST $18
        LD E,A
        LD D,$00
        ADD HL,DE
        LD A,(HL)
        RET

; ===========================================================================
; Enter the indexed byte read with the alternate RAM base.
; ===========================================================================

READ_PLAYER_COUNT_BYTE:
        LD HL,$4F2F
        JR NATIVE_313F
        DB $21,$41,$4F,$CB,$C6,$06,$05,$18,$02,$06,$01,$CD,$46,$31,$7E,$80 ; $314B
        DB $27,$77,$C3,$85,$2D,$DD,$21,$38,$4E,$DD,$CB,$00,$AE,$DD,$CB,$07 ; $315B
        DB $9E,$EF,$E6,$F8,$F6,$05,$D3,$01,$CD,$F1,$31,$CD,$1E,$2A,$D7,$D6 ; $316B
        DB $04,$06,$89,$38,$0B,$06,$88,$28,$07,$06,$08,$3D,$28,$02,$06,$00 ; $317B
        DB $78,$32,$1E,$4F,$3E,$08,$32,$24,$4F,$D7,$3C,$CB,$3F,$32,$23,$4F ; $318B
        DB $CD,$C2,$30,$FF,$5D,$DB,$31,$32,$D6,$4F,$CD,$91,$2D,$C3,$8F,$26 ; $319B
        DB $DF,$CD,$E4,$31,$4F,$21,$25,$4F,$A6,$20,$11,$79,$B6,$77,$CD,$EB ; $31AB
        DB $31,$EB,$CD,$C2,$30,$47,$07,$07,$07,$07,$B0,$12,$CD,$EB,$31,$E6 ; $31BB
        DB $0F,$32,$22,$4F,$7E,$1F,$1F,$1F,$1F,$E6,$0F,$32,$21,$4F,$C3,$A8 ; $31CB
        DB $2D,$30,$40,$50,$60,$70,$80,$90,$99,$47,$AF,$37,$17,$10,$FD,$C9 ; $31DB
        DB $DF,$FF,$5D,$25,$4F,$C9,$F3,$3E,$04,$D3,$19,$3E,$28,$D3,$0C,$21 ; $31EB
        DB $2A,$32,$E5,$21,$2E,$07,$11,$D7,$FF,$D9,$21,$56,$07,$11,$27,$00 ; $31FB
        DB $3E,$FF,$E3,$46,$23,$E3,$08,$EF,$1F,$38,$01,$05,$08,$77,$23,$77 ; $320B
        DB $19,$D9,$77,$23,$77,$19,$D9,$10,$F4,$CB,$3F,$20,$E5,$E1,$C9,$07 ; $321B
        DB $07,$06,$06,$05,$05,$04,$04,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E ; $322B
        DB $03,$18,$02,$1E,$04,$DF,$BB,$C0,$CB,$60,$C8,$3A,$1E,$4F,$CB,$67 ; $323B
        DB $C0,$FD,$21,$38,$4E,$FD,$7E,$00,$E6,$C0,$FE,$80,$C0,$CD,$8F,$32 ; $324B
        DB $C0,$21,$42,$4F,$CB,$CE,$FD,$7E,$05,$F6,$80,$4F,$E6,$07,$FF,$5B ; $325B
        DB $7F,$32,$7B,$FD,$86,$02,$DD,$77,$01,$7A,$FD,$86,$04,$DD,$77,$02 ; $326B
        DB $DD,$71,$00,$C9,$03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03,$0A,$FD,$0A ; $327B
        DB $FC,$03,$FC,$FC,$DD,$21,$4A,$4E,$06,$08,$11,$0A,$00,$DD,$CB,$00 ; $328B
        DB $7E,$C8,$DD,$19,$10,$F7,$C9,$21,$4A,$4E,$06,$08,$CD,$C0,$32,$11 ; $329B
        DB $0A,$00,$19,$10,$F7,$C9,$21,$4D,$4E,$06,$08,$CD,$23,$33,$11,$0A ; $32AB
        DB $00,$19,$10,$F7,$C9,$7E,$E6,$E0,$FE,$80,$C0,$E5,$3A,$1E,$4F,$CB ; $32BB
        DB $67,$20,$41,$7E,$E6,$07,$5F,$16,$00,$E5,$CB,$5E,$21,$13,$33,$19 ; $32CB
        DB $19,$5E,$23,$56,$28,$04,$CB,$2A,$CB,$2B,$E1,$23,$7E,$83,$FE,$A0 ; $32DB
        DB $30,$22,$77,$5F,$23,$7E,$82,$FE,$08,$38,$19,$FE,$5A,$30,$15,$77 ; $32EB
        DB $57,$23,$E5,$CB,$66,$20,$03,$23,$23,$23,$CD,$AA,$27 ; $32FB

; ===========================================================================
; Restore HL and set object status bits.
; ===========================================================================

OBJECT_RESTORE_FLAGS:
        POP HL
        SET 5,(HL)
        SET 7,(HL)
        POP HL
        RET
        POP HL
        SET 6,(HL)
        RET
        DB $00,$FE,$02,$FE,$02,$00,$02,$02,$00,$02,$FE,$02,$FE,$00,$FE,$FE ; $3313

; ===========================================================================
; Update status bits and conditionally invoke the record helper.
; ===========================================================================

OBJECT_REFRESH_FLAGS:
        BIT 7,(HL)
        RET Z
        RES 7,(HL)
        PUSH HL
        BIT 6,(HL)
        RES 6,(HL)
        CALL NZ,OBJECT_SET_MAGIC_POINTER
        POP HL
        BIT 5,(HL)
        RET Z
        LD A,(HL)
        XOR $70
        LD (HL),A
        PUSH HL
        IN A,($08)
        CALL OBJECT_SET_MAGIC_POINTER
        POP HL
        IN A,($08)
        AND A
        RET Z
        PUSH HL
        DEC HL
        DEC HL
        DEC HL
        SET 5,(HL)
        POP HL
        RET

; ===========================================================================
; Select descriptor offset and initialize a byte through its pointer.
; ===========================================================================

OBJECT_SET_MAGIC_POINTER:
        BIT 4,(HL)
        LD DE,$0003
        JR Z,NATIVE_3353
        ADD HL,DE

NATIVE_3353:
        INC HL
        LD A,(HL)
        OUT ($0C),A
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        LD (HL),$80
        RET

; ===========================================================================
; Scan eight ten-byte indexed records.
; ===========================================================================

OBJECT_SCAN_EIGHT:
        LD IY,$4E4A
        LD B,$08

NATIVE_3365:
        PUSH BC
        CALL $3372
        POP BC
        LD DE,$000A
        ADD IY,DE
        DJNZ NATIVE_3365
        RET
        DB $FD,$46,$00,$CB,$78,$C8,$FD,$CB,$03,$7E,$C0,$CB,$70,$20,$3C,$CB ; $3372
        DB $68,$C8,$FD,$7E,$01,$FE,$98,$38,$3B,$21,$1E,$4F,$CB,$6E,$20,$2B ; $3382
        DB $FD,$7E,$02,$D6,$2D,$FE,$02,$30,$22,$CB,$EE,$21,$41,$4F,$CB,$DE ; $3392
        DB $01,$50,$00,$F7,$CD,$1E,$2A,$CD,$C2,$30,$CB,$3F,$D6,$0B,$2F,$A7 ; $33A2
        DB $27,$32,$D7,$4F,$CD,$EB,$31,$A7,$CC,$02,$2A,$FD,$36,$00,$00,$FD ; $33B2
        DB $CB,$03,$FE,$C9,$DD,$21,$9A,$4E,$CD,$2A,$24,$CD,$2A,$34,$DD,$21 ; $33C2
        DB $CE,$4E,$CD,$1D,$34,$DD,$21,$DF,$4E,$CD,$1D,$34,$DD,$21,$F0,$4E ; $33D2
        DB $CD,$22,$34,$DD,$21,$07,$4F,$CD,$22,$34,$DD,$21,$AC,$4E,$CD,$27 ; $33E2
        DB $34,$DD,$21,$BD,$4E,$CD,$27,$34,$CD,$BD,$33,$01,$0B,$08,$DD,$21 ; $33F2
        DB $38,$4E,$DD,$7E,$02,$FD,$96,$01,$80,$B9,$D0,$DD,$7E,$04,$FD,$96 ; $3402
        DB $02,$80,$B9,$D0,$DD,$E5,$FD,$E1,$C3,$26,$2E,$CD,$80,$25,$18,$08 ; $3412
        DB $CD,$99,$29,$18,$03,$CD,$57,$2C,$DD,$CB,$00,$7E,$C8,$18,$19,$FD ; $3422
        DB $21,$4A,$4E,$D9,$06,$08,$11,$0A,$00,$D9,$CD,$45,$34,$D9,$FD,$19 ; $3432
        DB $10,$F7,$C9 ; $3442

; ===========================================================================
; Compare coordinate differences and set collision/status bits.
; ===========================================================================

OBJECT_COMPARE_COORDINATES:
        BIT 7,(IY+$00)
        RET Z
        LD A,C
        SUB (IY+$01)
        ADD A,H
        CP L
        RET NC
        LD A,B
        SUB (IY+$02)
        ADD A,D
        CP E
        RET NC
        SET 6,(IY+$00)
        SET 5,(IX+$00)
        RET
        DB $3E,$10,$18,$01,$AF,$32,$24,$4F,$21,$1E,$4F,$CB,$E6,$CB,$F6,$FF ; $3461
        DB $51,$02,$F3,$FF,$1D,$98,$00,$08,$5B,$00,$3E,$F4,$D3,$01,$DF,$CD ; $3471
        DB $E4,$31,$2F,$21,$25,$4F,$A6,$77,$DF,$FF,$5D,$3B,$4F,$32,$23,$4F ; $3481
        DB $35,$11,$00,$00,$21,$41,$4F,$20,$13,$23,$E5,$CD,$54,$31,$21,$1E ; $3491
        DB $4F,$CB,$D6,$D7,$FE,$09,$D4,$54,$31,$D7,$57,$E1,$CB,$EE,$D7,$EB ; $34A1
        DB $47,$AF,$57,$C6,$25,$27,$30,$01,$14,$10,$F8,$6F,$7A,$84,$27,$67 ; $34B1
        DB $22,$D3,$4F,$44,$4D,$F7,$F3,$3A,$1E,$4F,$CB,$57,$21,$1B,$2B,$28 ; $34C1
        DB $03,$21,$57,$35,$11,$20,$0C,$0E,$64,$FF,$34,$21,$23,$4F,$11,$88 ; $34D1
        DB $0C,$01,$6C,$01,$28,$0B,$D7,$FE,$0A,$38,$06,$11,$80,$0C,$01,$6C ; $34E1
        DB $82,$FF,$36,$FF,$35,$24,$1C,$24,$39,$35,$FF,$35,$24,$2C,$68,$44 ; $34F1
        DB $35,$FF,$37,$24,$3C,$68,$84,$D3,$4F,$3A,$1E,$4F,$CB,$57,$28,$1F ; $3501
        DB $FF,$35,$1C,$52,$2C,$4A,$35,$D7,$FE,$09,$D8,$1E,$7C,$3E,$53,$FF ; $3511
        DB $32,$3E,$31,$CD,$2B,$35,$3E,$32,$0E,$28,$1E,$1C,$FF,$32,$C9,$3A ; $3521
        DB $38,$4E,$E6,$80,$C2,$DE,$2A,$C9,$53,$55,$52,$52,$45,$4E,$44,$45 ; $3531
        DB $52,$53,$00,$42,$4F,$4E,$55,$53,$00,$31,$20,$45,$58,$54,$52,$41 ; $3541
        DB $20,$53,$48,$49,$50,$00,$53,$59,$53,$54,$45,$4D,$00,$DD,$21,$C0 ; $3551
        DB $4D,$06,$10,$C5,$CD,$74,$35,$CD,$ED,$35,$C1,$11,$15,$00,$DD,$19 ; $3561
        DB $10,$F1,$C9,$DD,$CB,$00,$7E,$C0,$EF,$E6,$7F,$DD,$77,$04,$D6,$50 ; $3571
        DB $F5,$30,$02,$ED,$44,$5F,$EF,$E6,$3F,$C6,$08,$DD,$77,$08,$D6,$28 ; $3581
        DB $F5,$30,$02,$ED,$44,$BB,$38,$0A,$53,$CD,$CA,$35,$57,$21,$00,$01 ; $3591
        DB $18,$0A,$57,$7B,$CD,$CA,$35,$6B,$67,$11,$00,$01,$F1,$DC,$36,$30 ; $35A1
        DB $DD,$75,$05,$DD,$74,$06,$F1,$DC,$78,$25,$DD,$73,$01,$DD,$72,$02 ; $35B1
        DB $CF,$28,$FD,$F6,$80,$DD,$77,$00,$C9,$ED ; $35C1

; ===========================================================================
; Shift/add arithmetic using the original register and stack sequence.
; ===========================================================================

SIGNED_SCALE_HELPER:
        LD B,H
        LD C,A
        LD B,$FF
        LD E,$00
        LD H,E
        LD L,E
        LD A,$10

NATIVE_35D5:
        EX DE,HL
        ADD HL,HL
        EX DE,HL
        ADC HL,HL
        PUSH HL
        ADD HL,BC
        JR NC,NATIVE_35E0
        EX (SP),HL
        INC DE

NATIVE_35E0:
        POP HL
        DEC A
        JR NZ,NATIVE_35D5
        SRL E
        SRL E
        SRL E
        SRL E
        RET
        DB $DD,$CB,$00,$7E,$C8,$DD,$CB,$0A,$7E,$C0,$0E,$00,$DD,$6E,$01,$DD ; $35ED
        DB $66,$02,$CB,$7C,$11,$80,$00,$C4,$78,$25,$19,$DD,$75,$01,$DD,$74 ; $35FD
        DB $02,$DD,$5E,$03,$DD,$56,$04,$19,$7C,$FE,$10,$38,$65,$FE,$90,$30 ; $360D
        DB $61,$DD,$BE,$04,$28,$01,$0C,$DD,$75,$03,$DD,$74,$04,$DD,$6E,$05 ; $361D
        DB $DD,$66,$06,$CB,$7C,$11,$40,$00,$C4,$78,$25,$19,$DD,$75,$05,$DD ; $362D
        DB $74,$06,$DD,$5E,$07,$DD,$56,$08,$19,$7C,$FE,$08,$38,$34,$FE,$48 ; $363D
        DB $30,$30,$DD,$BE,$08,$28,$01,$0C,$DD,$75,$07,$DD,$74,$08,$0D,$F8 ; $364D
        DB $3A,$11,$4F,$D6,$51,$2F,$1F,$1F,$1F,$E6,$0F,$DD,$77,$09,$DD,$5E ; $365D
        DB $04,$DD,$56,$08,$DD,$7E,$00,$E6,$03,$01,$0A,$00,$21,$86,$36,$C3 ; $366D
        DB $81,$27,$DD,$36,$00,$00,$DD,$CB,$0A ; $367D

; Three descriptor pointers.
MOVING_RECORD_DESCRIPTOR_TABLE:
        DW $C9FE
        DW $368E
        DW $3691
        DB $94,$36,$01

; Descriptor bytes following the three pointer entries.
MOVING_RECORD_DESCRIPTOR_BYTES:
        DB $01,$40,$01,$01,$80,$01,$01,$C0

; ===========================================================================
; Decrement a nonzero record counter.
; ===========================================================================

DECREMENT_RECORD_COUNT:
        LD A,(HL)
        AND A
        JP Z,NATIVE_369E
        DEC (HL)
        RET

NATIVE_369E:
        INC HL

; ===========================================================================
; Refresh record flags and handle intercept state.
; ===========================================================================

REFRESH_RECORD_FLAGS:
        BIT 7,(HL)
        RET Z
        RES 7,(HL)
        PUSH HL
        BIT 6,(HL)
        RES 6,(HL)
        CALL NZ,$36C2
        POP HL
        BIT 5,(HL)
        RET Z
        LD A,(HL)
        XOR $70
        LD (HL),A
        PUSH HL
        IN A,($08)
        CALL $36C2
        POP HL
        IN A,($08)
        AND A
        RET Z
        SET 3,(HL)

; ===========================================================================
; Select a descriptor and copy rows using the original stride and alternate registers.
; ===========================================================================

COPY_PATTERN_ROWS:
        RET
        BIT 4,(HL)
        LD DE,$0005
        JR Z,NATIVE_36CA
        ADD HL,DE

NATIVE_36CA:
        INC HL
        LD A,(HL)
        OUT ($0C),A
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        PUSH DE
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        POP HL
        LD A,(DE)
        EX AF,AF'
        LD A,(DE)
        INC DE
        SUB $28
        NEG
        LD C,A
        LD A,(DE)
        INC DE
        EXX
        LD B,A

NATIVE_36E5:
        EXX
        EX AF,AF'
        LD B,A
        EX AF,AF'

NATIVE_36E9:
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        DJNZ NATIVE_36E9
        LD (HL),B
        ADD HL,BC
        EXX
        DJNZ NATIVE_36E5
        RET

; ===========================================================================
; Evaluate relative object coordinates and update its display state.
; ===========================================================================

UPDATE_RELATIVE_OBJECT:
        LD IX,$4EF0
        CALL NATIVE_3700
        LD IX,$4F07

NATIVE_3700:
        LD A,(IX+$00)
        LD B,A
        AND $C0
        CP $80
        RET NZ
        LD A,(IX+$11)
        AND $8F
        RET NZ
        LD A,B
        RRA
        AND $06
        ADD A,$02
        LD C,A
        LD IY,$4E38
        LD A,(IX+$02)
        SUB (IY+$02)
        LD E,$00
        JR NC,NATIVE_372B
        ADD A,C
        JR C,NATIVE_372B
        SET 0,E
        NEG

NATIVE_372B:
        LD D,A
        CP $22
        JR NC,NATIVE_3732
        SET 2,E

NATIVE_3732:
        LD A,(IX+$04)
        SUB (IY+$04)
        JR NC,NATIVE_3741
        ADD A,C
        JR C,NATIVE_3741
        SET 1,E
        NEG

NATIVE_3741:
        CP $22
        JR NC,NATIVE_3747
        SET 3,E

NATIVE_3747:
        LD B,$80
        EX AF,AF'
        LD A,E
        AND $0C
        CP $0C
        JR NZ,NATIVE_3753
        SET 5,B

NATIVE_3753:
        EX AF,AF'
        SRL C
        CP D
        JR C,NATIVE_378D
        SET 4,B
        LD A,(IX+$04)
        BIT 1,E
        JR Z,NATIVE_3771
        ADD A,C
        ADD A,C
        ADD A,$0A
        CP $53
        JR C,NATIVE_376C
        RES 5,B

NATIVE_376C:
        CP $4B
        RET NC
        JR NATIVE_3783

NATIVE_3771:
        SUB $12
        RET C
        BIT 5,B
        JR Z,NATIVE_377B
        SUB $08
        RET C

NATIVE_377B:
        CP $08
        JR NC,NATIVE_3783
        RES 5,B
        ADD A,$08

NATIVE_3783:
        LD D,A
        LD A,(IX+$02)
        ADD A,C
        BIT 3,E
        LD E,A
        JR NATIVE_37AB

NATIVE_378D:
        LD A,(IX+$02)
        BIT 0,E
        JR Z,NATIVE_379A
        ADD A,C
        ADD A,C
        ADD A,$0A
        JR NATIVE_37A2

NATIVE_379A:
        SUB $12
        BIT 5,B
        JR Z,NATIVE_37A2
        SUB $08

NATIVE_37A2:
        CP $88
        RET NC
        LD E,A
        LD A,(IX+$04)
        ADD A,C
        LD D,A

NATIVE_37AB:
        LD (IX+$15),E
        LD (IX+$16),D
        PUSH IX
        POP HL
        PUSH BC
        LD BC,$0011
        ADD HL,BC
        POP BC
        PUSH HL
        CALL $27AA
        POP HL
        LD (HL),B
        RET

; ===========================================================================
; Advance pattern state and test the intercept register.
; ===========================================================================

UPDATE_PATTERN_FLAGS:
        LD A,(HL)
        AND $07
        JP Z,NATIVE_37C8
        INC (HL)

NATIVE_37C8:
        BIT 3,(HL)
        RES 3,(HL)
        JR NZ,SELECT_PATTERN_RENDER_MODE
        BIT 7,(HL)
        RET Z
        LD A,(HL)
        XOR $81
        LD (HL),A
        IN A,($08)
        PUSH HL
        CALL SELECT_PATTERN_RENDER_MODE
        POP HL
        IN A,($08)
        AND A
        RET Z
        SET 6,(HL)
        RET

; ===========================================================================
; Select the pattern descriptor and transfer to the row-copy path.
; ===========================================================================

SELECT_PATTERN_RENDER_MODE:
        BIT 4,(HL)
        JR Z,NATIVE_37FC
        LD DE,$3825
        BIT 5,(HL)
        LD A,$08
        JR Z,NATIVE_37F2
        LD A,$10

NATIVE_37F2:
        EXX
        LD B,A
        EXX
        LD C,$27
        LD A,$01
        JP NATIVE_380F

NATIVE_37FC:
        LD DE,$381D
        BIT 5,(HL)
        LD C,$26
        LD A,$02
        JR Z,NATIVE_380B
        LD C,$24
        LD A,$04

NATIVE_380B:
        EXX
        LD B,$02
        EXX

NATIVE_380F:
        EX AF,AF'
        INC HL
        LD A,(HL)
        OUT ($0C),A
        INC HL
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        EXX
        JP $36E5
        DB $A0,$A2,$0A,$08,$0A,$08,$A0,$A2,$20,$20,$80,$80,$20,$20,$80,$20 ; $381D
        DB $20,$20,$80,$80,$20,$20,$80,$20,$51,$53 ; $382D

SOUND_REGISTERS_3837:
        DB $40,$88,$28,$88,$60,$50,$40,$20 ; sound register image

SOUND_STREAM_383F:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3837
        DB SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB SND_AUX_COUNTDOWN,$06
        DB SND_YIELD,$20
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_3850:
        DB $50,$AA,$38,$00,$20,$80,$FF,$29 ; sound register image

SOUND_REGISTERS_3858:
        DB $20,$88,$28,$08,$50,$40,$30,$20 ; sound register image

SOUND_STREAM_3860:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3850
        DB SND_MODULATOR_1,$81,$01,$00,$50,$0A,$17
        DB SND_AUX_COUNTDOWN,$08
        DB SND_YIELD,$08
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3858
        DB SND_MODULATOR_1,$82,$01,$08,$20,$02,$10
        DB SND_AUX_COUNTDOWN,$04
        DB SND_YIELD,$70
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_387F:
        DB $20,$44,$24,$8C,$70,$50,$30,$50 ; sound register image

SOUND_STREAM_3887:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_387F
        DB SND_MODULATOR_1,$86,$04,$38,$50,$01,$10
        DB SND_YIELD,$60
        DB SND_JUMP
        DW SOUND_STREAM_3887

SOUND_REGISTERS_3897:
        DB $00,$DD,$3D,$00,$14,$10,$08,$50 ; sound register image

SOUND_STREAM_389F:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3897
        DB SND_MODULATOR_1,$90,$02,$30,$70,$01,$10
        DB SND_MODULATOR_2,$80,$01,$00,$70,$01,$17
        DB SND_YIELD,$70
        DB SND_CLEAR_PORTS
        DB SND_YIELD,$FF
        DB SND_END

SOUND_REGISTERS_38B7:
        DB $08,$99,$39,$00,$10,$70,$E0,$08 ; sound register image

SOUND_STREAM_38BF:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_38B7
        DB SND_MODULATOR_1,$80,$01,$09,$20,$01,$17
        DB SND_AUX_COUNTDOWN,$04
        DB SND_YIELD,$17
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_STREAM_38D0:
        DB SND_CLEAR_PORTS
        DB SND_PORT_10,$1A
        DB SND_PORT_11,$BD
        DB SND_PORT_12,$5E
        DB SND_PORT_16,$FF
        DB SND_YIELD,$20
        DB SND_PORT_16,$00
        DB SND_YIELD,$01
        DB SND_PORT_16,$FF
        DB SND_YIELD,$10
        DB SND_PORT_16,$00
        DB SND_YIELD,$01
        DB SND_PORT_16,$FF
        DB SND_YIELD,$10
        DB SND_PORT_11,$8D
        DB SND_PORT_12,$46
        DB SND_YIELD,$40
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_38F3:
        DB $20,$88,$18,$00,$89,$87,$85,$20 ; sound register image

SOUND_STREAM_38FB:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_38F3
        DB SND_AUX_COUNTDOWN,$06
        DB SND_YIELD,$0C
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_3905:
        DB $00,$DD,$1D,$00,$55,$44,$33,$30 ; sound register image

SOUND_STREAM_390D:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3905
        DB SND_MODULATOR_1,$90,$02,$20,$40,$01,$10
        DB SND_MODULATOR_2,$80,$02,$00,$40,$01,$17
        DB SND_AUX_COUNTDOWN,$20
        DB SND_YIELD,$40
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_3925:
        DB $00,$88,$08,$4C,$50,$48,$40,$14 ; sound register image

SOUND_STREAM_392D:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3925
        DB SND_MODULATOR_1,$80,$04,$14,$34,$04,$10
        DB SND_AUX_COUNTDOWN,$06
        DB SND_YIELD,$20
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_393E:
        DB $04,$00,$3F,$00,$30,$00,$00,$08 ; sound register image

SOUND_STREAM_3946:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_393E
        DB SND_MODULATOR_1,$81,$02,$10,$50,$06,$13
        DB SND_AUX_COUNTDOWN,$04
        DB SND_YIELD,$08
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_3957:
        DB $80,$99,$29,$00,$80,$60,$40,$80 ; sound register image

SOUND_STREAM_395F:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3957
        DB SND_MODULATOR_1,$81,$05,$20,$80,$01,$10
        DB SND_YIELD,$C0
        DB SND_YIELD,$C0
        DB SND_YIELD,$3C
        DB SND_PORT_15,$3F
        DB SND_PORT_16,$FF
        DB SND_PORT_10,$24
        DB SND_MODULATOR_1,$90,$01,$1C,$28,$01,$17
        DB SND_YIELD,$96
        DB SND_MODULATOR_2,$94,$01,$04,$40,$01,$13
        DB SND_MODULATOR_1,$86,$01,$00,$50,$01,$17
        DB SND_YIELD,$40
        DB SND_END

SOUND_REGISTERS_3990:
        DB $20,$66,$39,$00,$42,$3D,$38,$20 ; sound register image

SOUND_STREAM_3998:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_3990
        DB SND_MODULATOR_1,$80,$01,$20,$40,$02,$10
        DB SND_AUX_COUNTDOWN,$02
        DB SND_YIELD,$10
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_39A9:
        DB $20,$88,$28,$00,$8D,$50,$18,$20 ; sound register image

SOUND_STREAM_39B1:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_39A9
        DB SND_MODULATOR_1,$80,$01,$20,$40,$02,$10
        DB SND_MODULATOR_2,$80,$01,$20,$A0,$08,$17
        DB SND_AUX_COUNTDOWN,$06
        DB SND_YIELD,$10
        DB SND_CLEAR_PORTS
        DB SND_END

SOUND_REGISTERS_39C9:
        DB $00,$EE,$0E,$00,$7E,$5E,$4A,$1A ; sound register image

SOUND_REGISTERS_39D1:
        DB $00,$EE,$0E,$00,$A8,$46,$3E,$1A ; sound register image

SOUND_STREAM_39D9:
        DB SND_CLEAR_PORTS
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_39C9
        DB SND_YIELD,$20
        DB SND_PORT_11,$46
        DB SND_PORT_12,$70
        DB SND_PORT_13,$8D
        DB SND_YIELD,$20
        DB SND_PORT_11,$3E
        DB SND_PORT_12,$5E
        DB SND_PORT_13,$96
        DB SND_YIELD,$30
        DB SND_PORT_16,$00
        DB SND_PORT_15,$00
        DB SND_YIELD,$01
        DB SND_WRITE_BLOCK
        DW SOUND_REGISTERS_39D1
        DB SND_YIELD,$08
        DB SND_PORT_11,$2E
        DB SND_PORT_12,$4A
        DB SND_PORT_13,$BD
        DB SND_YIELD,$60
        DB SND_CLEAR_PORTS
        DB SND_YIELD,$FF
        DB SND_END
        DB $FF ; $3A06

; Pattern: 3 bytes per row, 4 rows.
PATTERN_3A07:
        DB $03,$04
        DB $00,$3F,$20
        DB $97,$D5,$83
        DB $9F,$55,$88
        DB $00,$3F,$0C

; Pattern: 3 bytes per row, 4 rows.
PATTERN_3A15:
        DB $03,$04
        DB $00,$2A,$08
        DB $97,$F5,$8C
        DB $97,$D5,$81
        DB $00,$2A,$30

; Pattern: 3 bytes per row, 4 rows.
PATTERN_3A23:
        DB $03,$04
        DB $00,$15,$03
        DB $95,$FD,$A0
        DB $95,$7D,$B0
        DB $00,$15,$02

; Pattern: 2 bytes per row, 4 rows.
PATTERN_3A31:
        DB $02,$04
        DB $30,$FC
        DB $8F,$57
        DB $13,$EB
        DB $2C,$FC

; Pattern: 2 bytes per row, 4 rows.
PATTERN_3A3B:
        DB $02,$04
        DB $83,$C0
        DB $3D,$30
        DB $04,$B0
        DB $E3,$C0

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3A45:
        DB $01,$04
        DB $C8
        DB $30
        DB $1B
        DB $0C

; Pattern: 1 bytes per row, 3 rows.
PATTERN_3A4B:
        DB $01,$03
        DB $80
        DB $00
        DB $C0

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3A50:
        DB $02,$07
        DB $00,$FC
        DB $03,$68
        DB $0D,$BC
        DB $56,$C0
        DB $0D,$BC
        DB $03,$68
        DB $00,$FC

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3A60:
        DB $02,$07
        DB $FC,$00
        DB $A7,$00
        DB $F9,$C0
        DB $0E,$54
        DB $F9,$C0
        DB $A7,$00
        DB $FC,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3A70:
        DB $02,$07
        DB $EC,$EC
        DB $EC,$EC
        DB $DB,$9C
        DB $36,$70
        DB $0D,$C0
        DB $01,$00
        DB $01,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3A80:
        DB $02,$07
        DB $40,$00
        DB $13,$F0
        DB $09,$6C
        DB $34,$F8
        DB $37,$30
        DB $3B,$C0
        DB $0E,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3A90:
        DB $02,$07
        DB $00,$04
        DB $3F,$10
        DB $E5,$80
        DB $BC,$70
        DB $33,$70
        DB $0F,$B0
        DB $02,$C0

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3AA0:
        DB $02,$07
        DB $0E,$00
        DB $3B,$C0
        DB $37,$30
        DB $34,$F8
        DB $09,$6C
        DB $13,$F0
        DB $40,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3AB0:
        DB $02,$07
        DB $02,$C0
        DB $0F,$B0
        DB $33,$70
        DB $BC,$70
        DB $E5,$80
        DB $3F,$10
        DB $00,$04

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3AC0:
        DB $01,$04
        DB $0B
        DB $07
        DB $07
        DB $0B

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3AC6:
        DB $01,$04
        DB $0E
        DB $06
        DB $06
        DB $0E

; Pattern: 2 bytes per row, 4 rows.
PATTERN_3ACC:
        DB $02,$04
        DB $F0,$A0
        DB $C5,$20
        DB $C5,$20
        DB $F0,$A0

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3AD6:
        DB $02,$06
        DB $A8,$3F
        DB $A8,$3F
        DB $A1,$4F
        DB $A1,$4F
        DB $A8,$3F
        DB $A8,$3F

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3AE4:
        DB $02,$06
        DB $FC,$2A
        DB $FC,$2A
        DB $F1,$4A
        DB $F1,$4A
        DB $FC,$2A
        DB $FC,$2A

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3AF2:
        DB $02,$06
        DB $02,$C0
        DB $02,$C0
        DB $01,$C0
        DB $01,$C0
        DB $02,$C0
        DB $02,$C0

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3B00:
        DB $02,$06
        DB $03,$80
        DB $03,$80
        DB $01,$80
        DB $01,$80
        DB $03,$80
        DB $03,$80

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3B0E:
        DB $01,$04
        DB $AF
        DB $97
        DB $97
        DB $AF

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3B14:
        DB $01,$04
        DB $FA
        DB $D6
        DB $D6
        DB $FA

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3B1A:
        DB $01,$04
        DB $2C
        DB $1C
        DB $1C
        DB $2C

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3B20:
        DB $01,$04
        DB $38
        DB $18
        DB $18
        DB $38

; Pattern: 1 bytes per row, 2 rows.
PATTERN_3B26:
        DB $01,$02
        DB $B0
        DB $70

; Pattern: 1 bytes per row, 2 rows.
PATTERN_3B2A:
        DB $01,$02
        DB $60
        DB $F0

; Pattern: 1 bytes per row, 2 rows.
PATTERN_3B2E:
        DB $01,$02
        DB $D0
        DB $E0

; Pattern: 1 bytes per row, 2 rows.
PATTERN_3B32:
        DB $01,$02
        DB $F0
        DB $90

; Pattern: 2 bytes per row, 8 rows.
PATTERN_3B36:
        DB $02,$08
        DB $2A,$A8
        DB $20,$08
        DB $C8,$10
        DB $10,$81
        DB $02,$08
        DB $C4,$30
        DB $30,$0C
        DB $3F,$FC

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3B48:
        DB $02,$06
        DB $20,$28
        DB $C9,$18
        DB $00,$01
        DB $92,$03
        DB $34,$F0
        DB $3F,$0C

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3B56:
        DB $01,$04
        DB $88
        DB $10
        DB $43
        DB $3C

; Pattern: 3 bytes per row, 10 rows.
PATTERN_3B5C:
        DB $03,$0A
        DB $00,$DC,$00
        DB $03,$CF,$00
        DB $0F,$F3,$C0
        DB $3E,$1D,$00
        DB $FE,$FC,$00
        DB $FB,$D0,$00
        DB $FA,$FC,$00
        DB $3E,$91,$00
        DB $0F,$EC,$00
        DB $00,$F0,$00

; Pattern: 3 bytes per row, 10 rows.
PATTERN_3B7C:
        DB $03,$0A
        DB $00,$00,$00
        DB $03,$00,$00
        DB $0F,$03,$C0
        DB $3C,$CD,$F0
        DB $E1,$DF,$30
        DB $EB,$3C,$B0
        DB $FA,$A6,$C0
        DB $3E,$BF,$00
        DB $0F,$F0,$00
        DB $03,$00,$00

; Pattern: 3 bytes per row, 9 rows.
PATTERN_3B9C:
        DB $03,$09
        DB $00,$00,$00
        DB $00,$DC,$00
        DB $03,$CF,$C0
        DB $00,$76,$70
        DB $00,$5E,$F0
        DB $03,$3A,$B0
        DB $36,$6B,$C0
        DB $08,$FB,$00
        DB $02,$FC,$00

; Pattern: 3 bytes per row, 8 rows.
PATTERN_3BB9:
        DB $03,$08
        DB $00,$00,$00
        DB $03,$BC,$00
        DB $0E,$AB,$00
        DB $3D,$BA,$C0
        DB $37,$CE,$C0
        DB $F1,$74,$80
        DB $3C,$0F,$C0
        DB $00,$03,$00

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3BD3:
        DB $01,$04
        DB $F4
        DB $B8
        DB $1F
        DB $2C

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3BD9:
        DB $01,$04
        DB $0C
        DB $53
        DB $BE
        DB $20

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3BDF:
        DB $01,$04
        DB $38
        DB $F7
        DB $1C
        DB $3B

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3BE5:
        DB $01,$04
        DB $0C
        DB $B6
        DB $1C
        DB $BC

; Pattern: 2 bytes per row, 5 rows.
PATTERN_3BEB:
        DB $02,$05
        DB $12,$00
        DB $3B,$40
        DB $EE,$00
        DB $1B,$40
        DB $04,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3BF7:
        DB $02,$07
        DB $24,$80
        DB $06,$C4
        DB $47,$20
        DB $20,$38
        DB $CC,$E0
        DB $19,$84
        DB $04,$C0

; Pattern: 3 bytes per row, 10 rows.
PATTERN_3C07:
        DB $03,$0A
        DB $02,$20,$00
        DB $0C,$CC,$80
        DB $21,$03,$00
        DB $04,$00,$90
        DB $80,$00,$40
        DB $20,$00,$30
        DB $70,$00,$20
        DB $10,$00,$80
        DB $38,$E4,$40
        DB $02,$32,$00

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3C27:
        DB $01,$04
        DB $0C
        DB $11
        DB $6C
        DB $07

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3C2D:
        DB $01,$04
        DB $00
        DB $00
        DB $0B
        DB $06

; Pattern: 2 bytes per row, 5 rows.
PATTERN_3C33:
        DB $02,$05
        DB $01,$00
        DB $E0,$C0
        DB $40,$40
        DB $C2,$C0
        DB $04,$00

; Pattern: 2 bytes per row, 4 rows.
PATTERN_3C3F:
        DB $02,$04
        DB $04,$00
        DB $03,$00
        DB $08,$40
        DB $30,$00

; Pattern: 1 bytes per row, 4 rows.
PATTERN_3C49:
        DB $01,$04
        DB $00
        DB $08
        DB $11
        DB $0C

; Pattern: 1 bytes per row, 3 rows.
PATTERN_3C4F:
        DB $01,$03
        DB $00
        DB $03
        DB $04

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3C54:
        DB $02,$06
        DB $00,$30
        DB $03,$70
        DB $28,$40
        DB $AD,$F0
        DB $0B,$40
        DB $00,$70

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3C62:
        DB $02,$06
        DB $08,$00
        DB $0A,$00
        DB $2E,$00
        DB $34,$C0
        DB $5D,$40
        DB $CC,$F0

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3C70:
        DB $02,$06
        DB $D0,$00
        DB $1E,$00
        DB $F7,$A0
        DB $12,$80
        DB $DC,$00
        DB $C0,$00

; Pattern: 2 bytes per row, 6 rows.
PATTERN_3C7E:
        DB $02,$06
        DB $F3,$30
        DB $17,$50
        DB $31,$C0
        DB $0B,$80
        DB $0A,$00
        DB $02,$00

; Pattern: 2 bytes per row, 8 rows.
PATTERN_3C8C:
        DB $02,$08
        DB $03,$B0
        DB $3F,$DC
        DB $EC,$BC
        DB $F0,$33
        DB $E8,$07
        DB $F9,$DF
        DB $3E,$7C
        DB $0F,$C0

; Pattern: 2 bytes per row, 8 rows.
PATTERN_3C9E:
        DB $02,$08
        DB $00,$F0
        DB $0D,$CC
        DB $3C,$DF
        DB $E8,$07
        DB $EC,$1B
        DB $EA,$EC
        DB $3B,$F0
        DB $0C,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3CB0:
        DB $02,$07
        DB $00,$00
        DB $03,$F0
        DB $3D,$F8
        DB $C4,$33
        DB $EC,$0A
        DB $3A,$2C
        DB $0B,$F0

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3CC0:
        DB $02,$07
        DB $00,$00
        DB $0A,$B0
        DB $3D,$28
        DB $34,$08
        DB $F0,$2C
        DB $37,$F0
        DB $0F,$40

; Pattern: 2 bytes per row, 5 rows.
PATTERN_3CD0:
        DB $02,$05
        DB $36,$00
        DB $A2,$C0
        DB $4C,$40
        DB $E2,$80
        DB $27,$00

; Pattern: 2 bytes per row, 5 rows.
PATTERN_3CDC:
        DB $02,$05
        DB $2D,$00
        DB $44,$80
        DB $D5,$C0
        DB $84,$40
        DB $1E,$00

; Pattern: 2 bytes per row, 7 rows.
PATTERN_3CE8:
        DB $02,$07
        DB $01,$00
        DB $01,$00
        DB $0D,$C0
        DB $36,$70
        DB $DB,$9C
        DB $EC,$EC
        DB $EC,$EC

; Pattern: 2 bytes per row, 5 rows.
PATTERN_3CF8:
        DB $02,$05
        DB $1B,$00
        DB $CC,$40
        DB $B7,$80
        DB $4C,$C0
        DB $39,$00

; Pattern: 2 bytes per row, 4 rows.
PATTERN_3D04:
        DB $02,$04
        DB $A0,$F0
        DB $85,$30
        DB $85,$30
        DB $A0,$F0
        DB $FF,$FF,$FF,$FF ; $3D0E

; ===========================================================================
; Original 19 four-byte bitmap rows.
; ===========================================================================

BITMAP_BYTES_3D12:
        DB $01,$55,$54,$00
        DB $01,$AA,$A4,$00
        DB $05,$AA,$A5,$00
        DB $16,$AA,$A9,$40
        DB $5A,$BF,$EA,$50
        DB $6A,$BF,$EA,$90
        DB $6A,$FA,$FA,$90
        DB $6B,$FA,$FE,$90
        DB $6B,$EA,$BE,$90
        DB $6B,$EA,$BE,$90
        DB $6B,$EA,$BE,$90
        DB $6B,$FA,$FE,$90
        DB $6A,$FA,$FA,$90
        DB $6A,$BF,$EA,$90
        DB $5A,$BF,$EA,$50
        DB $16,$AA,$A9,$40
        DB $05,$AA,$A5,$00
        DB $01,$AA,$A4,$00
        DB $01,$55,$54,$00

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW PATTERN_3CE8
        DW PATTERN_3A90
        DW PATTERN_3A60
        DW PATTERN_3AB0
        DW PATTERN_3A70
        DW PATTERN_3AA0
        DW PATTERN_3A50
        DW PATTERN_3A80
        DW PATTERN_3C27
        DW PATTERN_3BEB
        DW PATTERN_3BF7
        DW PATTERN_3C07
        DW PATTERN_3BF7
        DW PATTERN_3BEB
        DW PATTERN_3C27
        DW PATTERN_3C2D
        DW PATTERN_3BD3
        DW PATTERN_3C54
        DW PATTERN_3C8C
        DW PATTERN_3B5C
        DW PATTERN_3BD9
        DW PATTERN_3C62
        DW PATTERN_3C9E
        DW PATTERN_3B7C
        DW PATTERN_3BDF
        DW PATTERN_3C70
        DW PATTERN_3CB0
        DW PATTERN_3B9C
        DW PATTERN_3BE5
        DW PATTERN_3C7E
        DW PATTERN_3CC0
        DW PATTERN_3BB9
        DW PATTERN_3BF7
        DW PATTERN_3BEB
        DW PATTERN_3C27
        DW PATTERN_3C2D
        DW PATTERN_3A07
        DW PATTERN_3A15
        DW PATTERN_3A23
        DW PATTERN_3A15
        DW PATTERN_3A31
        DW PATTERN_3A3B
        DW PATTERN_3A45
        DW PATTERN_3A4B
        DW PATTERN_3CF8
        DW PATTERN_3CD0
        DW PATTERN_3CDC
        DW PATTERN_3CD0
        DW PATTERN_3C33
        DW PATTERN_3C3F
        DW PATTERN_3C49
        DW PATTERN_3C4F
        DW PATTERN_3B26
        DW PATTERN_3B2E
        DW PATTERN_3B2A
        DW PATTERN_3B32
        DW PATTERN_3B0E
        DW PATTERN_3B1A
        DW PATTERN_3B14
        DW PATTERN_3B20
        DW PATTERN_3D04
        DW PATTERN_3AC0
        DW PATTERN_3ACC
        DW PATTERN_3AC6
        DW PATTERN_3AD6
        DW PATTERN_3AF2
        DW PATTERN_3AE4
        DW PATTERN_3B00
        DW PATTERN_3B36
        DW PATTERN_3B48
        DW PATTERN_3B56
        DW PATTERN_3C2D
; Bank 1
SOUND_EVENT_00:
        DB $01
        DW SOUND_STREAM_3887
SOUND_EVENT_01:
        DB $01
        DW SOUND_STREAM_3887
SOUND_EVENT_02:
        DB $03
        DW SOUND_STREAM_389F
SOUND_EVENT_03:
        DB $02
        DW SOUND_STREAM_383F
SOUND_EVENT_04:
        DB $02
        DW SOUND_STREAM_38BF
SOUND_EVENT_05:
        DB $03
        DW SOUND_STREAM_38D0
SOUND_EVENT_06:
        DB $02
        DW SOUND_STREAM_38FB
SOUND_EVENT_07:
        DB $02
        DW SOUND_STREAM_383F
; Bank 2
SOUND_EVENT_08:
        DB $04
        DW SOUND_STREAM_390D
SOUND_EVENT_09:
        DB $02
        DW SOUND_STREAM_392D
SOUND_EVENT_10:
        DB $02
        DW SOUND_STREAM_3946
SOUND_EVENT_11:
        DB $02
        DW SOUND_STREAM_38BF
SOUND_EVENT_12:
        DB $02
        DW SOUND_STREAM_38BF
SOUND_EVENT_13:
        DB $03
        DW SOUND_STREAM_38D0
SOUND_EVENT_14:
        DB $02
        DW SOUND_STREAM_383F
SOUND_EVENT_15:
        DB $02
        DW SOUND_STREAM_383F
; Bank 3
SOUND_EVENT_16:
        DB $03
        DW SOUND_STREAM_395F
SOUND_EVENT_17:
        DB $02
        DW SOUND_STREAM_3998
SOUND_EVENT_18:
        DB $02
        DW SOUND_STREAM_3860
SOUND_EVENT_19:
        DB $02
        DW SOUND_STREAM_38BF
SOUND_EVENT_20:
        DB $02
        DW SOUND_STREAM_39B1
SOUND_EVENT_21:
        DB $03
        DW SOUND_STREAM_39D9
SOUND_EVENT_22:
        DB $02
        DW SOUND_STREAM_383F
SOUND_EVENT_23:
        DB $02
        DW SOUND_STREAM_383F
        DB $C3,$04,$3F,$C3,$3F,$3E,$C3,$79,$3F ; $3E36

; ===========================================================================
; Select the pending sound event from three eight-bit event banks.
; ===========================================================================

SOUND_SELECT_EVENT:
        LD HL,RAM_SOUND_EVENTS_HIGH
        LD DE,SOUND_EVENT_16
        PUSH HL
        CALL SOUND_SCAN_EVENT_BITS
        POP HL
        DEC HL
        LD DE,SOUND_EVENT_08
        PUSH HL
        CALL SOUND_SCAN_EVENT_BITS
        POP HL
        DEC HL
        LD DE,SOUND_EVENT_00
        CALL SOUND_SCAN_EVENT_BITS
        LD A,(RAM_SOUND_COUNTDOWN)
        AND A
        RET NZ
        JP SOUND_RESUME

; ===========================================================================
; Scan the lowest pending bit and compare event priority.
; ===========================================================================

SOUND_SCAN_EVENT_BITS:
        LD A,(HL)
        LD (HL),$00

SOUND_SELECT_3E65:
        SRL A
        JR C,SOUND_SELECT_3E6F
        INC DE
        INC DE
        INC DE
        JR NZ,SOUND_SELECT_3E65
        RET

SOUND_SELECT_3E6F:
        LD HL,RAM_SOUND_PRIORITY
        PUSH HL
        LD A,(HL)
        DEC A
        JR NZ,SOUND_SELECT_3E7D
        LD HL,(RAM_SOUND_STREAM)
        LD (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_3E7D:
        LD A,(DE)
        INC HL
        POP HL
        CP (HL)
        RET C
        JR NZ,SOUND_SELECT_3E8A
        LD A,(RAM_SOUND_AUX_COUNTDOWN)
        AND A
        RET NZ
        LD A,(HL)

SOUND_SELECT_3E8A:
        EX DE,HL
        INC HL
        LD C,(HL)
        INC HL
        LD B,(HL)
        LD (RAM_SOUND_STREAM),BC
        LD (DE),A
        XOR A
        LD (RAM_SOUND_COUNTDOWN),A
        LD (RAM_SOUND_AUX_COUNTDOWN),A
        RET

; ===========================================================================
; Resume the current sound stream when playback is active.
; ===========================================================================

SOUND_RESUME:
        LD A,(RAM_SOUND_PRIORITY)
        AND A
        RET Z
        LD HL,(RAM_SOUND_STREAM)
        EX DE,HL

; Sound command loop: DE is the command-stream pointer.
; Push the continuation, fetch the command and index its 16-bit target.
; ===========================================================================
; Fetch a sound command through DE and dispatch via its indexed handler.
; ===========================================================================

SOUND_COMMAND_LOOP:
        LD HL,SOUND_COMMAND_LOOP
        PUSH HL
        LD A,(DE)
        INC DE
        LD HL,SOUND_COMMAND_TABLE
        LD C,A
        LD B,$00
        ADD HL,BC
        ADD HL,BC
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        JP (HL)

SOUND_WRITE_PORT_10:
        LD C,$10
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_11:
        LD C,$11
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_12:
        LD C,$12
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_13:
        LD C,$13
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_14:
        LD C,$14
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_15:
        LD C,$15
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_16:
        LD C,$16
        JR SOUND_WRITE_PORT

SOUND_WRITE_PORT_17:
        LD C,$17

SOUND_WRITE_PORT:
        LD A,(DE)
        INC DE
        OUT (C),A
        RET

; Command $0F: absolute stream jump (little-endian address).
SOUND_JUMP_STREAM:
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        RET

; Command $0C: set the auxiliary countdown.
SOUND_SET_AUX_COUNTDOWN:
        LD A,(DE)
        LD (RAM_SOUND_AUX_COUNTDOWN),A
        INC DE
        RET

; Command $0D: yield for the specified tick count, saving DE.
SOUND_YIELD:
        POP HL
        LD A,(DE)
        LD (RAM_SOUND_COUNTDOWN),A
        INC DE
        EX DE,HL
        LD (RAM_SOUND_STREAM),HL
        RET

; Command $0E: exit the current stream; restore the saved stream if any.
SOUND_END_STREAM:
        POP HL
        LD HL,(RAM_SOUND_SAVED_STREAM)
        LD A,H
        OR L
        LD (RAM_SOUND_PRIORITY),A
        RET Z
        LD (RAM_SOUND_STREAM),HL
        LD A,$01
        LD (RAM_SOUND_PRIORITY),A
        RET

; Clear playback state and hardware. Separate native entry.
SOUND_RESET:
        CALL SOUND_CLEAR_PORTS
        LD (RAM_SOUND_PRIORITY),A
        LD (RAM_SOUND_COUNTDOWN),A
        LD H,A
        LD L,A
        LD (RAM_SOUND_SAVED_STREAM),HL
        RET

; Command $08: output eight bytes from the specified ROM address.
SOUND_WRITE_BLOCK:
        LD BC,$0818
        LD A,(DE)
        INC DE
        LD L,A
        LD A,(DE)
        INC DE
        LD H,A
        OTIR
        RET

; Command $09: disable modulators and clear eight sound registers.
SOUND_CLEAR_PORTS:
        XOR A
        LD (RAM_SOUND_MODULATOR_1),A
        LD (RAM_SOUND_MODULATOR_2),A
        LD BC,$0818
SOUND_CLEAR_LOOP:
        OUT (C),A
        DJNZ SOUND_CLEAR_LOOP
        RET

; Commands $0A/$0B: configure an eight-byte modulator record.
SOUND_SETUP_MODULATOR_1:
        LD HL,RAM_SOUND_MODULATOR_1
        JR SOUND_SETUP_MODULATOR

SOUND_SETUP_MODULATOR_2:
        LD HL,RAM_SOUND_MODULATOR_2
SOUND_SETUP_MODULATOR:
        CALL SOUND_COPY_BYTE
        BIT 2,A
        JR Z,SOUND_MODULATOR_CONTINUE
        LD A,$FF
        LD (RAM_SOUND_COUNTDOWN),A
SOUND_MODULATOR_CONTINUE:
        LD (HL),$01
        INC HL
        CALL SOUND_COPY_BYTE
        CALL SOUND_COPY_BYTE
        CALL SOUND_COPY_BYTE
        CALL SOUND_COPY_BYTE
        LD (HL),$00
        INC HL
SOUND_COPY_BYTE:
        LD A,(DE)
        INC DE
        LD (HL),A
        INC HL
        RET

; Sixteen little-endian sound command handler addresses.
; ===========================================================================
; Little-endian native handler addresses indexed by sound command.
; ===========================================================================

SOUND_COMMAND_TABLE:
        DW SOUND_WRITE_PORT_10 ; command $00
        DW SOUND_WRITE_PORT_11 ; command $01
        DW SOUND_WRITE_PORT_12 ; command $02
        DW SOUND_WRITE_PORT_13 ; command $03
        DW SOUND_WRITE_PORT_14 ; command $04
        DW SOUND_WRITE_PORT_15 ; command $05
        DW SOUND_WRITE_PORT_16 ; command $06
        DW SOUND_WRITE_PORT_17 ; command $07
        DW SOUND_WRITE_BLOCK ; command $08
        DW SOUND_CLEAR_PORTS ; command $09
        DW SOUND_SETUP_MODULATOR_1 ; command $0A
        DW SOUND_SETUP_MODULATOR_2 ; command $0B
        DW SOUND_SET_AUX_COUNTDOWN ; command $0C
        DW SOUND_YIELD ; command $0D
        DW SOUND_END_STREAM ; command $0E
        DW SOUND_JUMP_STREAM ; command $0F

; Periodic sound update and modulator service.

; ===========================================================================
; Service the playback countdowns and both modulation records.
; ===========================================================================

SOUND_TICK:
        LD A,(RAM_SOUND_PRIORITY)
        AND A
        RET Z
        LD HL,RAM_SOUND_AUX_COUNTDOWN
        LD A,(HL)
        AND A
        CALL NZ,SOUND_DEC_AUX
        INC HL
        LD A,(HL)
        AND A
        RET Z
        DEC (HL)
        LD HL,RAM_SOUND_MODULATOR_1
        CALL SOUND_UPDATE_MODULATOR
        LD HL,RAM_SOUND_MODULATOR_2

; ===========================================================================
; Update one modulation record and write its selected sound port.
; ===========================================================================

SOUND_UPDATE_MODULATOR:
        BIT 7,(HL)
        RET Z
        LD C,(HL)
        LD E,L
        LD D,H
        BIT 2,C
        CALL NZ,SOUND_HOLD_COUNTDOWN
        INC HL
        DEC (HL)
        RET NZ
        PUSH DE
        INC HL
        LD A,(HL)
        DEC HL
        LD (HL),A
        INC HL
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD A,D
        SUB E
        CP (HL)
        JR NC,SOUND_3FB4
        LD (HL),$01

SOUND_3FB4:
        LD A,(HL)
        BIT 0,C
        JR Z,SOUND_3FBB
        NEG

SOUND_3FBB:
        INC HL
        BIT 4,C
        JR NZ,SOUND_3FEB
        ADD A,(HL)
        LD (HL),A
        LD B,E
        CP E
        JR C,SOUND_3FD0
        LD B,D
        CP D
        JR NC,SOUND_3FD0

SOUND_3FCA:
        INC HL
        LD C,(HL)
        OUT (C),A
        POP DE
        RET

SOUND_3FD0:
        BIT 1,C
        JR Z,SOUND_3FDB
        LD A,C
        XOR $01
        EX (SP),HL
        LD (HL),A
        EX (SP),HL
        LD C,A

SOUND_3FDB:
        BIT 0,C
        LD (HL),D
        JR NZ,SOUND_3FE1
        LD (HL),E

SOUND_3FE1:
        LD A,B
        BIT 3,C
        JR Z,SOUND_3FE9
        DEC HL
        INC (HL)
        INC HL

SOUND_3FE9:
        JR SOUND_3FCA

SOUND_3FEB:
        LD A,D
        SUB E
        LD B,A
        LD A,R

SOUND_3FF0:
        SUB B
        JP NC,SOUND_3FF0
        ADD A,B
        ADD A,E
        JR SOUND_3FCA

SOUND_HOLD_COUNTDOWN:
        LD A,$02
        LD (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC (HL)
        RET
