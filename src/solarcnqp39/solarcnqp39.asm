;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE 39 CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3EA5
; Original   : solarcnqp39.bin — SHA-1 eba87f0296ff0759eb25a094ea98fd05d9eb91b6
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0013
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

        ORG     $2000

;*******************************************************************************
; Cartridge startup metadata and restart vectors
;*******************************************************************************

CART_HEADER:
        DB      $55,$18,$02,$C1,$20,$20,$20

RST08_VECTOR:
        JP      RST08_RANDOM_2BIT
RST10_VECTOR:
        JP      RST10_READ_PLAYER_STATE
RST18_VECTOR:
        JP      RST18_READ_STATE
RST20_VECTOR:
        JP      RST20_INDEX_ADDRESS
RST28_VECTOR:
        JP      READ_RANDOM
RST30_VECTOR:
        JP      UPDATE_SCORE

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:

;*******************************************************************************
; Interrupt vector words and preceding zero byte.
;*******************************************************************************

IRQ_VECTOR_TABLE:
        DB      $00
        DW      IRQ_SAVE_CONTEXT,IRQ_MAIN,IRQ_SECONDARY
        DB      $FF,$1B,$00,$4F,$B0,$00,$00,$11,$C1,$20,$FF,$4D,$A9,$20,$01,$F3 ; $2020
        DB      $4F,$7E,$3D,$FE,$04,$30,$F3,$FF,$4D,$B6,$20,$01,$2F,$4F,$3A,$F3 ; $2030
        DB      $4F,$47,$7E,$A7,$28,$F1,$23,$77,$10,$FC,$FF,$35,$38,$20,$05,$B6 ; $2040
        DB      $20,$FF,$35,$30,$30,$45,$B4,$20,$FF,$35,$40,$20,$2C,$57,$35,$3E ; $2050
        DB      $31,$08,$16,$30,$21,$2B,$4F,$3A,$F3,$4F,$47,$0E,$09,$C5,$E5,$1E ; $2060
        DB      $00,$21,$14,$2B,$FF,$34,$1E,$38,$08,$FF,$32,$3C,$08,$06,$01,$E1 ; $2070
        DB      $E5,$1E,$58,$FF,$4E,$7E,$A7,$20,$06,$1E,$58,$FF,$36,$18,$F2,$35 ; $2080
        DB      $E1,$C1,$23,$7A,$C6,$08,$57,$10,$D4,$FF,$51,$2D ; $2090

;*******************************************************************************
; Set interrupt vector page and initial player state.
;*******************************************************************************

ENTER_GAME:
        DI
        LD      A,$20
        LD      I,A
        LD      A,$01
        LD      ($4F2F),A
        JP      GAME_ENTRY

TEXT_NUMBER_OF_PLAYERS:
        DB      "# OF PLAYERS",0

TEXT_NUMBER_OF_SHIPS:
        DB      "# OF SHIPS",0

TEXT_GAME_TITLE:
        DB      "SOLAR CONQUERER",0

;*******************************************************************************
; Write video timing values $1A and $B6.
;*******************************************************************************

SET_VIDEO_TIMING_A:
        LD      A,$1A
        OUT     ($0D),A
        LD      A,$B6
        OUT     ($0F),A
        RET

;*******************************************************************************
; Write video timing values $1C and $90.
;*******************************************************************************

SET_VIDEO_TIMING_B:
        LD      A,$1C
        OUT     ($0D),A
        LD      A,$90
        OUT     ($0F),A
        RET

;*******************************************************************************
; Write video timing values $1E and $C8.
;*******************************************************************************

SET_VIDEO_TIMING_C:
        LD      A,$1E
        OUT     ($0D),A
        LD      A,$C8
        OUT     ($0F),A
        RET

;*******************************************************************************
; Save both register banks, call the frame service and restore context.
;*******************************************************************************

IRQ_SAVE_CONTEXT:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      AF,AF'
        PUSH    AF
        EXX
        PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    FRAME_UPDATE_OBJECTS

IRQ_RESTORE_CONTEXT:
        POP     HL
        POP     DE
        POP     BC
        EXX
        POP     AF
        EX      AF,AF'
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RET

;*******************************************************************************
; Save context, configure interrupt control and call the frame update.
;*******************************************************************************

IRQ_MAIN:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL
        EX      AF,AF'
        PUSH    AF
        EXX
        PUSH    BC
        PUSH    DE
        PUSH    HL
        LD      A,$80
        OUT     ($09),A
        CALL    SET_VIDEO_TIMING_C
        EI
        CALL    FRAME_SERVICE
        JP      IRQ_RESTORE_CONTEXT

;*******************************************************************************
; Save selected registers and service the secondary interrupt.
;*******************************************************************************

IRQ_SECONDARY:
        PUSH    AF
        PUSH    HL
        PUSH    BC
        LD      A,$AC
        OUT     ($09),A
        CALL    UPDATE_COLOR_IF_ENABLED
        CALL    SET_VIDEO_TIMING_B
        POP     BC
        POP     HL
        POP     AF
        EI
        RET

;*******************************************************************************
; Write the cached color when the state flag permits.
;*******************************************************************************

UPDATE_COLOR_IF_ENABLED:
        LD      A,($4F24)
        BIT     1,A
        RET     Z
        LD      A,($4F10)
        OUT     ($04),A
        RET

;*******************************************************************************
; Update a timed state, control flags, Magic register and two video bytes.
;*******************************************************************************

PERIODIC_STATE_UPDATE:
        LD      A,($4FEB)
        AND     $07
        RET     NZ
        LD      HL,$4F24
        BIT     1,(HL)
        RET     NZ
        LD      DE,$4F11
        LD      A,(DE)
        CP      $50
        JR      C,CHECK_VIDEO_THRESHOLD
        SET     1,(HL)
        LD      A,$02
        LD      ($4FDC),A
        RET

CHECK_VIDEO_THRESHOLD:
        CP      $3C
        LD      A,$04
        JR      C,UPDATE_VIDEO_CONTROL
        SET     2,(HL)
        LD      A,$08

UPDATE_VIDEO_CONTROL:
        OUT     ($19),A
        LD      A,(DE)
        AND     $03
        OR      $28
        OUT     ($0C),A
        EX      DE,HL
        LD      A,(HL)
        INC     (HL)
        SRL     A
        SRL     A
        ADD     A,$52
        LD      L,A
        LD      H,$0D
        LD      A,$88
        LD      (HL),A
        LD      BC,$0028
        ADD     HL,BC
        LD      (HL),A
        RET

;*******************************************************************************
; Dispatch updates for the active frame path and sound scheduler.
;*******************************************************************************

FRAME_SERVICE:
        CALL    PERIODIC_STATE_UPDATE
        LD      A,($4FEB)
        RRA
        JR      C,FRAME_UPDATE_ODD_RECORDS
        LD      HL,$4DC9
        CALL    $3697
        LD      HL,$4DF3
        CALL    $3697
        LD      HL,$4E1D
        CALL    $3697
        LD      HL,$4E47
        CALL    $3697
        LD      HL,$4E71
        CALL    $3697
        LD      HL,$4E9B
        CALL    $3697
        LD      HL,$4EC5
        CALL    $3697
        LD      HL,$4EEF
        CALL    $3697
        JP      FRAME_SOUND_TICK

FRAME_UPDATE_ODD_RECORDS:
        LD      HL,$4DDE
        CALL    $3697
        LD      HL,$4E08
        CALL    $3697
        LD      HL,$4E32
        CALL    $3697
        LD      HL,$4E5C
        CALL    $3697
        LD      HL,$4E86
        CALL    $3697
        LD      HL,$4EB0
        CALL    $3697
        LD      HL,$4EDA
        CALL    $3697
        LD      HL,$4F04
        CALL    $3697
        JP      FRAME_SOUND_TICK

FRAME_UPDATE_OBJECTS:
        LD      HL,$4E3E
        CALL    $3697
        CALL    $32B1
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_2218
        LD      HL,$4EB1
        CALL    $3697
        LD      HL,$4ED3
        CALL    $3697
        LD      HL,$4F01
        CALL    $37C1
        LD      HL,$4F0C
        CALL    $3697
        JP      NATIVE_2239

NATIVE_2218:
        CALL    NATIVE_3044
        LD      HL,$4EA0
        CALL    $3697
        LD      HL,$4EF5
        CALL    $3697
        LD      HL,$4EC2
        CALL    $3697
        LD      HL,$4EE4
        CALL    $3697
        LD      HL,$4F18
        CALL    $37C1

NATIVE_2239:
        CALL    $32A2
        CALL    NATIVE_2D2B

FRAME_SOUND_TICK:
        CALL    $3E3C
        JP      $0200

GAME_ENTRY:
        RST     $18
        RST     $38
        DB      INDEXB+1
        DW      $4F3B
        LD      A,(HL)
        AND     A
        JP      NZ,NATIVE_230C
        EX      DE,HL
        RST     $18
        RST     $38
        DB      INDEXB+1
        DW      $4F2A
        INC     A
        DAA
        LD      ($4F2A),A
        LD      (HL),A
        INC     A
        AND     $FE
        CP      $05
        JR      C,NATIVE_2264
        LD      A,$04

NATIVE_2264:
        LD      (DE),A
        DB      $FF,$00,$17,$B0,$00,$08,$19,$40,$23,$05,$DA,$20,$05,$78,$2A,$1D ; $2265
        DB      $00,$00,$A0,$58,$AA,$1D,$10,$08,$80,$40,$00,$35,$3C,$4B,$2C,$EE ; $2275
        DB      $22,$1D,$28,$54,$3C,$04,$00,$1D,$64,$54,$14,$04,$FF,$35,$00,$10 ; $2285
        DB      $06,$F4,$22,$35,$98,$10,$0E,$00,$23,$05,$C3,$27,$05,$E2,$30,$7B ; $2295
        DB      $01,$42,$4F,$19,$91,$25,$37,$00,$4A,$4E,$81,$2F,$4F,$02,$D7,$11 ; $22A5
        DB      $84,$4A,$01,$6C,$82,$FF,$36,$3E,$A2,$D3,$00,$3E,$D1,$D3,$01,$CD ; $22B5
        DB      $F8,$27,$FB,$FF,$43,$40,$23,$FF,$45,$81,$26,$CD,$DB,$22,$CD,$39 ; $22C5
        DB      $3E,$CD,$5E,$35,$18,$E9,$CD,$E5,$22,$C8,$21,$DE,$4F,$CB,$FE,$C9 ; $22D5
        DB      $DF,$C6,$0F,$4F,$ED,$78,$CB,$67,$C9 ; $22E5

TEXT_SPEED:
        DB      "SPEED",0
        DB      $50,$13,$4C,$13,$41,$13,$59,$13,$45,$13,$52,$00,$53,$13,$59,$13 ; $22F4
        DB      $53,$13,$54,$13,$45,$13,$4D,$00 ; $2304

NATIVE_230C:
        RST     $18
        RST     $38
        DB      INDEXB+1
        DW      $4F2A
        LD      ($4F2A),A
        DB      $FF,$07,$3D,$2A,$3E,$01,$CD,$C9,$2D,$FB,$CD,$F5,$2A,$CD,$5F,$33 ; $2314
        DB      $FF,$43,$40,$23,$FF,$45,$99,$25,$CD,$B9,$2E,$CD,$39,$3E,$CD,$67 ; $2324
        DB      $2B,$CD,$48,$23,$CD,$63,$24,$CD,$69,$28,$18,$DD,$00,$00,$00,$00 ; $2334
        DB      $00,$00,$00,$00,$DD,$21,$9A,$4E,$DD,$46,$00,$CB,$78,$C8,$DD,$4E ; $2344
        DB      $07,$CB,$79,$C0,$CB,$70,$C2,$E3,$23,$CB,$68,$C2,$FD,$23,$CB,$59 ; $2354
        DB      $C2,$FD,$23,$3A,$24,$4F,$1F,$DA,$F4,$23,$0E,$00,$78,$11,$00,$00 ; $2364
        DB      $E6,$0C,$28,$08,$CD,$1F,$24,$CB,$58,$C4,$78,$25,$DD,$6E,$02,$DD ; $2374
        DB      $66,$03,$E7,$7C,$DD,$BE,$03,$28,$01,$0C,$D6,$06,$FE,$92,$30,$60 ; $2384
        DB      $DD,$75,$02,$DD,$74,$03,$CD,$1F,$24,$CB,$60,$C4,$78,$25,$DD,$6E ; $2394
        DB      $04,$DD,$66,$05,$E7,$7C,$DD,$BE,$05,$28,$01,$0C,$D6,$09,$FE,$48 ; $23A4
        DB      $30,$3E,$DD,$75,$04,$DD,$74,$05,$0D,$F8,$DD,$34,$01,$DD,$5E,$03 ; $23B4
        DB      $DD,$56,$05,$78,$E6,$03,$DD,$CB,$00,$76,$21,$9E,$3D,$20,$0A,$21 ; $23C4
        DB      $7E,$3D,$47,$DD,$7E,$01,$E6,$0C,$B0,$01,$07,$00,$C3,$81,$27,$DD ; $23D4
        DB      $CB,$07,$9E,$DD,$36,$06,$03,$DD,$34,$00,$DD,$CB,$00,$56,$28,$CD ; $23E4
        DB      $DD,$36,$00,$00,$DD,$CB,$07,$FE,$C9,$21,$41,$4F,$CB,$D6,$78,$E6 ; $23F4
        DB      $03,$FF,$5D,$5F,$24,$06,$00,$4F,$F7,$CD,$2A,$24,$CD,$31,$34,$CD ; $2404
        DB      $3C,$24,$CD,$0C,$2E,$DD,$36,$00,$C0,$18,$A2,$78,$E6,$03,$FF,$5D ; $2414
        DB      $4F,$24,$5F,$16,$00,$C9 ; $2424

NATIVE_242A:
        LD      A,(IX+$00)
        AND     $03
        RST     $38
        DB      INDEXW+1
        DW      $2457
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET
        DB      $DD,$7E,$00,$E6,$03,$FF,$5B,$47,$24,$18,$EC,$0E,$08,$10,$08,$12 ; $243C
        DB      $08,$14,$08,$40,$20,$10,$08,$9C,$9A,$98,$96,$08,$05,$0A,$07,$0C ; $244C
        DB      $09,$0E,$0B,$10,$08,$06,$04,$DD,$21,$CE,$4E,$CD,$6E,$24,$DD,$21 ; $245C
        DB      $DF,$4E,$DD,$46,$00,$DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8,$CB,$70 ; $246C
        DB      $C2,$3B,$25,$CB,$68,$C2,$56,$25,$CB,$59,$C2,$56,$25,$3A,$24,$4F ; $247C
        DB      $1F,$DA,$4D,$25,$FD,$21,$38,$4E,$0E,$00,$D9,$FD,$7E,$02,$DD,$96 ; $248C
        DB      $02,$30,$02,$ED,$44,$57,$FD,$7E,$04,$DD,$96,$04,$30,$02,$ED,$44 ; $249C
        DB      $67,$2E,$28,$5D,$CB,$3C,$28,$0C,$CB,$3A,$20,$F8,$CB,$3D,$CB,$3C ; $24AC
        DB      $20,$FA,$18,$06,$CB,$3B,$CB,$3A,$20,$FA,$E5,$D9,$D1,$DD,$6E,$01 ; $24BC
        DB      $DD,$66,$02,$FD,$7E,$02,$94,$DC,$78,$25,$C6,$04,$FE,$08,$38,$12 ; $24CC
        DB      $E7,$7C,$FE,$A0,$30,$0C,$DD,$BE,$02,$28,$01,$0C,$DD,$75,$01,$DD ; $24DC
        DB      $74,$02,$D9,$D5,$D9,$D1,$DD,$6E,$03,$DD,$66,$04,$FD,$7E,$04,$94 ; $24EC
        DB      $DC,$78,$25,$C6,$02,$FE,$04,$38,$14,$E7,$7C,$DD,$BE,$04,$28,$01 ; $24FC
        DB      $0C,$D6,$08,$FE,$4E,$30,$06,$DD,$75,$03,$DD,$74,$04,$0D,$F8,$CD ; $250C
        DB      $3E,$2C,$DD,$7E,$00,$E6,$03,$DD,$5E,$02,$DD,$56,$04,$01,$06,$00 ; $251C
        DB      $DD,$CB,$00,$76,$21,$B6,$3D,$28,$03,$21,$BE,$3D,$C3,$81,$27,$DD ; $252C
        DB      $CB,$06,$9E,$DD,$36,$05,$04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20 ; $253C
        DB      $D1,$DD,$36,$00,$00,$DD,$CB,$06,$FE,$C9,$06,$10,$CD,$EF,$29,$CD ; $254C
        DB      $BC,$2D,$21,$40,$4F,$CB,$E6,$CD,$4C,$2C,$CD,$80,$25,$CD,$31,$34 ; $255C
        DB      $CD,$8C,$25,$CD,$0C,$2E,$01,$09,$00,$F7,$18,$A6 ; $256C

NATIVE_2578:
        LD      A,D
        CPL
        LD      D,A
        LD      A,E
        CPL
        LD      E,A
        INC     DE
        RET

NATIVE_2580:
        LD      DE,$0609
        LD      H,D
        LD      L,E
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET
        DB      $11,$0F,$08,$18,$F2,$5A,$7D,$F4,$00,$5A,$7D,$F4,$00,$54,$32,$32 ; $258C
        DB      $55,$E8,$25,$56,$36,$32,$57,$EC,$25,$58,$3A,$32,$59,$F0,$25,$5A ; $259C
        DB      $3E,$32,$5B,$F4,$25,$4E,$60,$31,$51,$D3,$25,$48,$B1,$2C,$47,$A8 ; $25AC
        DB      $2C,$06,$08,$26,$45,$8F,$26,$44,$57,$26,$43,$10,$2A,$0F,$45,$22 ; $25BC
        DB      $50,$57,$26,$42,$71,$26,$C0,$FF,$11,$FE,$CD,$F5,$36,$3A,$D7,$4F ; $25CC
        DB      $A7,$C8,$F3,$FF,$37,$10,$00,$0C,$82,$D7,$4F,$C9,$1E,$01,$18,$0A ; $25DC
        DB      $1E,$02,$18,$06,$1E,$03,$18,$02,$1E,$04,$DF,$BB,$C0,$21,$38,$4E ; $25EC
        DB      $7E,$E6,$A0,$FE,$80,$C0,$7E,$E6,$F0,$B0,$77,$C9,$CD,$46,$31,$A7 ; $25FC
        DB      $20,$22,$FF,$00,$05,$78,$2A,$05,$CB,$2A,$05,$E2,$30,$35,$10,$20 ; $260C
        DB      $4C,$4D,$26,$35,$30,$40,$08,$14,$2B,$02,$DF,$F6,$30,$1E,$68,$FF ; $261C
        DB      $32,$FF,$51,$00,$06,$04,$3A,$F3,$4F,$3C,$4F,$21,$2F,$4F,$34,$7E ; $262C
        DB      $B9,$38,$02,$36,$01,$CD,$46,$31,$A7,$C2,$45,$22,$10,$E8,$C3,$E6 ; $263C
        DB      $2A,$47,$41,$4D,$45,$20,$4F,$56,$45,$52,$00,$21,$24,$4F,$CB,$F6 ; $264C
        DB      $F3,$CD,$44,$30,$21,$1E,$4F,$CB,$76,$C8,$CB,$56,$CA,$C7,$34,$21 ; $265C
        DB      $DE,$4F,$CB,$F6,$C9,$3A,$1E,$4F,$CB,$77,$C0,$21,$23,$4F,$34,$3E ; $266C
        DB      $15,$32,$D6,$4F,$C9,$08,$0C,$23,$10,$0C,$23,$51,$8B,$26,$C0,$FF ; $267C
        DB      $11,$80,$C9 ; $268C

NATIVE_268F:
        LD      B,$00

NATIVE_2691:
        LD      A,($4E38)
        AND     $C0
        CP      $80
        RET     NZ
        LD      A,($4F1E)
        BIT     6,A
        RET     NZ
        LD      A,B
        CP      $0F
        RET     Z
        LD      A,($4ECE)
        LD      HL,$4EDF
        OR      (HL)
        LD      HL,$4EF0
        OR      (HL)
        LD      HL,$4F07
        OR      (HL)
        RLA
        JR      C,$26D3
        CALL    $31EB
        AND     A
        JR      NZ,$26D3
        LD      HL,$4F1E
        BIT     5,(HL)
        JR      Z,$26D3
        LD      A,($4E9A)
        LD      HL,$4EAC
        OR      (HL)
        LD      HL,$4EBD
        OR      (HL)
        RLA
        JR      C,$26F7
        JP      NATIVE_3461

;*******************************************************************************
; Select a native target using BIOS INDEXW and jump through HL.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        CALL    $26F7
        RST     $08
        RST     $38
        DB      INDEXW+1
        DW      $26DD
        EX      DE,HL
        JP      (HL)

;*******************************************************************************
; Four little-endian indexed native destinations.
;*******************************************************************************

OBJECT_DISPATCH_TABLE:
        DW      $27FF
        DW      $2752
        DW      $2B37
        DW      $26FD

;*******************************************************************************
; Test indexed record flags and mask the current state.
;*******************************************************************************

OBJECT_TEST_STATE:
        SCF
        BIT     7,(IX+$00)
        RET     Z
        ADD     IX,DE
        BIT     7,(IX+$00)
        RET     NZ
        LD      A,($4F1E)
        AND     C
        RET

;*******************************************************************************
; Set the pending byte at $4FD9.
;*******************************************************************************

OBJECT_SET_PENDING:
        LD      A,$01
        LD      ($4FD9),A
        RET

;*******************************************************************************
; Initialize indexed object state and derive values from the current object.
;*******************************************************************************

OBJECT_INIT_SLOT:
        SET     0,B
        LD      A,($4F1E)
        BIT     6,A
        JP      NZ,NATIVE_2691
        LD      IX,$4E9A
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_2691
        LD      HL,$4F41
        SET     1,(HL)
        RST     $08
        LD      D,A
        LD      A,($4E3C)
        CP      $2D
        LD      A,$09
        JR      NC,OBJECT_STORE_ATTRIBUTES
        LD      A,$48
        SET     4,D

OBJECT_STORE_ATTRIBUTES:
        LD      (IX+$05),A
        RST     $38
        DB      RANGED+1,$8C
        LD      (IX+$03),A
        CALL    DIVIDE_BY_50
        LD      B,C
        LD      A,($4E3A)
        CALL    DIVIDE_BY_50
        LD      A,C
        CP      B
        LD      A,$80
        JR      Z,NATIVE_2745
        SET     3,A
        JR      C,NATIVE_2745
        XOR     $0C

NATIVE_2745:
        OR      D
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Repeated subtraction by 50.
;*******************************************************************************

DIVIDE_BY_50:
        LD      C,$FF

DIVIDE_BY_50_LOOP:
        INC     C
        SUB     $32
        JR      NC,DIVIDE_BY_50_LOOP
        RET

;*******************************************************************************
; Find and initialize a free indexed object record.
;*******************************************************************************

OBJECT_ALLOCATE_SLOT:
        SET     1,B
        LD      HL,$4F21
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_2691
        LD      IX,$4ECE
        LD      DE,$0011
        LD      C,$08
        CALL    $26E5
        JP      NZ,NATIVE_2691
        CALL    $282E
        RET     NC
        LD      (IX+$04),B
        DEC     (HL)
        LD      (IX+$02),$93
        LD      (IX+$00),$80
        LD      HL,$4F40
        SET     3,(HL)
        RET

;*******************************************************************************
; Update indexed coordinates and record flags.
;*******************************************************************************

OBJECT_UPDATE_COORDINATES:
        PUSH    HL
        POP     IY
        PUSH    IX
        POP     HL
        ADD     HL,BC
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_2790
        LD      C,$05
        ADD     HL,BC

NATIVE_2790:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    NATIVE_27AA
        EX      (SP),HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        POP     HL
        SET     5,(HL)
        SET     7,(HL)

;*******************************************************************************
; Write descriptor attributes and transformed coordinates.
;*******************************************************************************

OBJECT_WRITE_DESCRIPTOR:
        RET

NATIVE_27AA:
        LD      A,($4F24)
        BIT     2,A
        LD      C,$20
        JR      Z,NATIVE_27B5
        LD      C,$10

NATIVE_27B5:
        LD      A,E
        AND     $03
        OR      C
        INC     HL
        LD      (HL),A
        CALL    NATIVE_30AD
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        RET

;*******************************************************************************
; Update video bytes using a repeated row loop.
;*******************************************************************************

UPDATE_VIDEO_PATTERN:
        LD      HL,$411D
        LD      C,$04

NATIVE_27C8:
        LD      B,$08

NATIVE_27CA:
        PUSH    HL
        EXX
        POP     HL
        RST     $28
        AND     $0F
        INC     A
        LD      B,A
        LD      DE,$0028

NATIVE_27D5:
        ADD     HL,DE
        DJNZ    NATIVE_27D5
        RST     $08
        INC     A
        LD      B,A

NATIVE_27DB:
        RST     $08
        JR      Z,NATIVE_27DB

NATIVE_27DE:
        RLCA
        RLCA
        DJNZ    NATIVE_27DE
        LD      (HL),A
        EXX
        INC     HL
        INC     HL
        INC     HL
        INC     HL
        DJNZ    NATIVE_27CA
        LD      DE,$0261
        BIT     0,C
        JR      Z,NATIVE_27F3
        DEC     DE
        DEC     DE

NATIVE_27F3:
        ADD     HL,DE
        DEC     C
        JR      NZ,NATIVE_27C8
        RET

;*******************************************************************************
; Mask and store the color state.
;*******************************************************************************

UPDATE_COLOR_STATE:
        RST     $28
        AND     $F6
        LD      ($4F10),A

;*******************************************************************************
; Find a free record in a second object array.
;*******************************************************************************

OBJECT_ALLOCATE_SECOND_SLOT:
        RET
        SET     2,B
        LD      HL,$4F22
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_2691
        LD      IX,$4EF0
        LD      DE,$0017
        LD      C,$80
        CALL    $26E5
        JP      NZ,NATIVE_2691
        CALL    $282E
        RET     NC
        LD      (IX+$04),B
        DEC     (HL)
        LD      HL,$4F42
        SET     4,(HL)
        LD      (IX+$02),$93
        LD      (IX+$00),$80
        RET

;*******************************************************************************
; Test candidate coordinate against active records.
;*******************************************************************************

CHECK_OBJECT_SPACING:
        RST     $28
        AND     $1F
        BIT     4,A
        LD      B,$14
        JR      Z,NATIVE_2839
        LD      B,$26

NATIVE_2839:
        ADD     A,B
        LD      B,A
        LD      C,$82
        LD      A,($4EF0)
        RLA
        JR      NC,NATIVE_2848
        LD      A,($4EF2)
        CP      C
        RET     NC

NATIVE_2848:
        LD      A,($4F07)
        RLA
        JR      NC,NATIVE_2853
        LD      A,($4F09)
        CP      C
        RET     NC

NATIVE_2853:
        LD      A,($4ECE)
        RLA
        JR      NC,NATIVE_285E
        LD      A,($4ED0)
        CP      C
        RET     NC

NATIVE_285E:
        LD      A,($4EDF)
        RLA
        CCF
        RET     C
        LD      A,($4EE1)
        CP      C
        RET

;*******************************************************************************
; Update indexed object flags and coordinates relative to the player.
;*******************************************************************************

UPDATE_TRACKING_OBJECT:
        LD      IX,$4EF0
        CALL    NATIVE_2874
        LD      IX,$4F07

NATIVE_2874:
        BIT     6,(IX+$11)
        JP      NZ,NATIVE_29CE
        LD      B,(IX+$00)
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_2950
        BIT     5,B
        JP      NZ,NATIVE_296A
        BIT     3,C
        JP      NZ,NATIVE_296A
        LD      A,($4F24)
        RRA
        JP      C,NATIVE_2961
        LD      IY,$4E38
        LD      C,$00
        LD      A,(IY+$02)
        SUB     (IX+$02)
        JR      NC,NATIVE_28AF
        NEG
        SET     0,C

NATIVE_28AF:
        LD      E,A
        LD      A,(IY+$04)
        SUB     (IX+$04)
        JR      NC,NATIVE_28BC
        NEG
        SET     1,C

NATIVE_28BC:
        LD      D,A
        CP      E
        JR      NC,NATIVE_28C1
        LD      A,E

NATIVE_28C1:
        LD      H,$04

NATIVE_28C3:
        DEC     H
        SUB     $28
        JR      NC,NATIVE_28C3
        LD      A,H
        RLCA
        RLCA
        LD      B,A
        LD      A,(IX+$00)
        AND     $F3
        OR      B
        LD      (IX+$00),A
        LD      B,A
        LD      A,H
        RST     $38
        DB      INDEXB+1
        DW      $29CA
        LD      L,A
        LD      H,$00
        LD      A,D
        CP      E
        LD      D,H
        LD      E,H
        EX      DE,HL
        JR      C,NATIVE_28ED
        BIT     1,C
        CALL    NZ,NATIVE_2578
        EX      DE,HL
        JR      NATIVE_28F2

NATIVE_28ED:
        BIT     0,C
        CALL    NZ,NATIVE_2578

NATIVE_28F2:
        PUSH    HL
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        RST     $20
        LD      A,H
        CP      $04
        JR      C,NATIVE_2911
        CP      $94
        JR      NC,NATIVE_2911
        CP      (IX+$02)
        JR      Z,NATIVE_290B
        INC     C

NATIVE_290B:
        LD      (IX+$01),L
        LD      (IX+$02),H

NATIVE_2911:
        POP     DE
        LD      L,(IX+$03)
        LD      H,(IX+$04)
        RST     $20
        LD      A,H
        CP      $0C
        JR      C,NATIVE_292E
        CP      $51
        JR      NC,NATIVE_292E
        CP      (IX+$04)
        JR      Z,NATIVE_2928
        INC     C

NATIVE_2928:
        LD      (IX+$03),L
        LD      (IX+$04),H

NATIVE_292E:
        DEC     C
        RET     M
        CALL    NATIVE_2C3E

NATIVE_2933:
        LD      A,(IX+$00)
        AND     $0F
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3DC6
        JR      Z,NATIVE_294D
        LD      HL,$3DE6

NATIVE_294D:
        JP      $2781

NATIVE_2950:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        BIT     2,(IX+$00)
        JR      Z,NATIVE_2933

NATIVE_2961:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

NATIVE_296A:
        LD      A,B
        RRA
        RRA
        AND     $03
        RST     $38
        DB      INDEXB+1
        DW      $2995
        LD      C,A
        LD      B,$00
        RST     $30
        LD      B,$01
        CALL    NATIVE_29EF
        CALL    NATIVE_2DAB
        LD      HL,$4F41
        SET     4,(HL)
        CALL    NATIVE_2999
        CALL    $3431
        CALL    NATIVE_29AD
        CALL    NATIVE_2E0C
        CALL    NATIVE_2C4C
        JR      $2933

;*******************************************************************************
; OBJECT_INDEX_VALUES
; Four values addressed by the indexed object-state lookup.
;*******************************************************************************
OBJECT_INDEX_VALUES:
        DB      $40,$30,$20,$10

NATIVE_2999:
        LD      A,(IX+$00)
        RRA
        RRA
        AND     $03
        RST     $38
        DB      INDEXW+1
        DW      $29C2

NATIVE_29A4:
        LD      H,D
        LD      L,E
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET

NATIVE_29AD:
        LD      A,(IX+$00)
        RRA
        RRA
        AND     $03
        RST     $38
        DB      INDEXW+1
        DW      $29BA
        JR      NATIVE_29A4
        DB      $0C,$08,$0E,$08,$10,$08,$12,$08,$06,$03,$08,$05,$0A,$07,$0C,$09 ; $29BA
        DB      $08,$10,$18,$20 ; $29CA

NATIVE_29CE:
        RES     6,(IX+$11)
        LD      C,(IX+$15)
        LD      B,(IX+$16)
        LD      HL,$080D
        LD      DE,$0813
        LD      A,(IX+$11)
        BIT     5,A
        JR      Z,NATIVE_29E7
        LD      E,$1B

NATIVE_29E7:
        BIT     4,A
        JR      NZ,NATIVE_29EC
        EX      DE,HL

NATIVE_29EC:
        JP      NATIVE_2E0C

NATIVE_29EF:
        CALL    $31EB
        SUB     B
        LD      (HL),A
        RET     NZ
        LD      HL,$4F1E
        BIT     5,(HL)
        JR      NZ,NATIVE_2A02
        LD      A,$10
        LD      ($4FD7),A
        RET

NATIVE_2A02:
        XOR     A
        LD      ($4FD7),A
        DI
        DB      $FF,$37,$10,$00,$00,$02,$D7,$4F,$C9,$21,$1E,$4F,$CB,$6E,$CB,$AE ; $2A07
        DB      $20,$02,$CB,$EE,$CD,$06,$2A ; $2A17

NATIVE_2A1E:
        LD      HL,$4F24
        SET     3,(HL)
        LD      HL,$2A2A
        DI
        JP      $36CB
        DB      $20,$DE,$06,$2F,$2A,$02,$06,$0A,$AA,$2A,$AA,$AF,$FE,$AF,$FE,$2A ; $2A2A
        DB      $AA,$0A,$AA,$05,$78,$2A,$05,$D1,$20,$17,$B6,$2C,$08,$19,$91,$25 ; $2A3A
        DB      $05,$08,$2B,$05,$83,$2A,$05,$E2,$30,$05,$0E,$2B,$05,$78,$2A,$05 ; $2A4A
        DB      $26,$31,$1D,$3F,$00,$07,$07,$AA,$37,$40,$00,$14,$01,$2F,$4F,$05 ; $2A5A
        DB      $6A,$2D,$7B,$10,$1E,$4F,$7B,$10,$24,$4F,$05,$08,$2B,$08,$F3,$FF ; $2A6A
        DB      $1B,$00,$40,$25,$0F,$00,$C3,$36,$3E,$FF,$00,$35,$58,$16,$24,$14 ; $2A7A
        DB      $2B,$37,$90,$12,$64,$01,$2F,$4F,$35,$28,$16,$2C,$22,$2B,$35,$30 ; $2A8A
        DB      $43,$2C,$1B,$2B,$35,$30,$2D,$28,$57,$35,$05,$DE,$2A,$02,$21,$2A ; $2A9A
        DB      $4F,$11,$60,$29,$01,$68,$82,$FF,$36,$DF,$FF,$5D,$3B,$4F,$11,$70 ; $2AAA
        DB      $3F,$01,$6C,$01,$FF,$36,$CD,$46,$31,$11,$00,$12,$01,$6C,$82,$FF ; $2ABA
        DB      $36,$DF,$47,$3E,$E0,$C6,$28,$10,$FC,$5F,$16,$00,$3E,$AA,$01,$18 ; $2ACA
        DB      $07,$FF,$1C,$C9,$FF,$35,$18,$53,$24,$28,$2B,$C9,$3E,$7D,$D3,$07 ; $2ADA
        DB      $FF,$00,$05,$78,$2A,$05,$E2,$30,$51,$78,$78,$21,$D8,$4F,$CB,$7E ; $2AEA
        DB      $C8,$36,$99,$CD,$E5,$22,$C8,$36,$00,$21,$DE,$4F,$CB,$FE,$CD,$E5 ; $2AFA
        DB      $22,$20,$FB,$C9,$CD,$E5,$22,$28,$FB,$C9,$50,$4C,$41,$59,$45,$52 ; $2B0A
        DB      $00,$50,$4C,$41,$4E,$45,$54,$00,$53,$48,$49,$50,$53,$00,$28,$50 ; $2B1A
        DB      $55,$4C,$4C,$20,$54,$52,$49,$47,$47,$45,$52,$29,$00,$CB,$D8,$3A ; $2B2A
        DB      $1E,$4F,$CB,$6F,$C2,$91,$26,$DD,$21,$AC,$4E,$11,$11,$00,$0E,$01 ; $2B3A
        DB      $CD,$E5,$26,$C2,$91,$26,$21,$42,$4F,$CB,$D6,$DD,$36,$04,$2D,$DD ; $2B4A
        DB      $36,$02,$8C,$DD,$36,$00,$80,$DA,$A8,$2C,$C3,$B1,$2C,$DD,$21,$AC ; $2B5A
        DB      $4E,$CD,$72,$2B,$DD,$21,$BD,$4E,$DD,$46,$00,$DD,$4E,$06,$CB,$79 ; $2B6A
        DB      $C0,$CB,$78,$C8,$CB,$70,$C2,$09,$2C,$CB,$68,$C2,$24,$2C,$CB,$59 ; $2B7A
        DB      $C2,$24,$2C,$3A,$24,$4F,$1F,$DA,$1B,$2C,$0E,$00,$DD,$6E,$01,$DD ; $2B8A
        DB      $66,$02,$7C,$CD,$6C,$2C,$19,$11,$80,$FF,$19,$7C,$FE,$A0,$30,$71 ; $2B9A
        DB      $DD,$BE,$02,$28,$01,$0C,$DD,$75,$01,$DD,$74,$02,$D7,$FE,$07,$11 ; $2BAA
        DB      $40,$00,$38,$02,$1E,$60,$DD,$7E,$00,$E6,$0C,$20,$01,$5A,$D6,$04 ; $2BBA
        DB      $CC,$78,$25,$DD,$6E,$03,$DD,$66,$04,$19,$7C,$DD,$BE,$04,$28,$01 ; $2BCA
        DB      $0C,$D6,$08,$FE,$4F,$30,$06,$DD,$75,$03,$DD,$74,$04,$0D,$F8,$CD ; $2BDA
        DB      $3E,$2C,$DD,$7E,$00,$E6,$03,$DD,$5E,$02,$DD,$56,$04,$01,$06,$00 ; $2BEA
        DB      $DD,$CB,$00,$76,$21,$A6,$3D,$28,$03,$21,$AE,$3D,$C3,$81,$27,$DD ; $2BFA
        DB      $CB,$06,$9E,$DD,$36,$05,$04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20 ; $2C0A
        DB      $D1,$DD,$36,$00,$00,$DD,$CB,$06,$FE,$C9,$21,$42,$4F,$CB,$DE,$CD ; $2C1A
        DB      $4C,$2C,$CD,$57,$2C,$CD,$31,$34,$CD,$64,$2C,$CD,$0C,$2E,$01,$05 ; $2C2A
        DB      $00,$F7,$18,$AE ; $2C3A

NATIVE_2C3E:
        LD      A,B
        AND     $FC
        LD      C,A
        LD      A,B
        INC     A
        AND     $03
        OR      C
        LD      (IX+$00),A
        LD      B,A
        RET

NATIVE_2C4C:
        LD      A,(IX+$00)
        AND     $F0
        OR      $40
        LD      (IX+$00),A
        RET

NATIVE_2C57:
        LD      HL,$0D10
        LD      DE,$0508
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET
        DB      $21,$12,$08,$11,$0E,$08,$18,$F1,$D9,$0F,$0F,$0F,$E6,$1F,$47,$CD ; $2C64
        DB      $C2,$30,$3D,$CB,$3F,$80,$FF,$5D,$85,$2C,$6F,$26,$00,$E5,$D9,$D1 ; $2C74
        DB      $C9,$07,$07,$07,$07,$08,$08,$08,$08,$09,$09,$09,$0A,$0A,$0B,$0B ; $2C84
        DB      $0C,$0C,$0D,$0E,$0F,$10,$11,$12,$13,$15,$17,$19,$1C,$20,$24,$2A ; $2C94
        DB      $33,$40,$55,$80,$21,$DB,$4F,$FD,$21,$AC,$4E,$18,$07,$21,$DC,$4F ; $2CA4
        DB      $FD,$21,$BD,$4E,$FD,$7E,$00,$E6,$C0,$FE,$80,$C0,$DD,$21,$38,$4E ; $2CB4
        DB      $DD,$7E,$00,$E6,$C0,$FE,$80,$C0,$36,$01,$0E,$00,$DD,$7E,$02,$FD ; $2CC4
        DB      $BE,$02,$30,$10,$DD,$7E,$04,$FD,$96,$04,$28,$08,$CB,$7B,$0E,$04 ; $2CD4
        DB      $38,$02,$0E,$08,$FD,$7E,$00,$E6,$F3,$B1,$FD,$77,$00,$D7,$FE,$03 ; $2CE4
        DB      $D8,$FD,$7E,$02,$FE,$82,$D0,$FE,$10,$D8,$DD,$BE,$02,$D8,$FD,$7E ; $2CF4
        DB      $04,$DD,$96,$04,$C6,$0F,$FE,$1E,$D0,$CD,$8F,$32,$C0,$21,$40,$4F ; $2D04
        DB      $CB,$F6,$FD,$7E,$02,$D6,$04,$DD,$77,$01,$FD,$7E,$04,$C6,$03,$DD ; $2D14
        DB      $77,$02,$DD,$36,$00,$8E,$C9 ; $2D24

NATIVE_2D2B:
        LD      HL,$4F1F
        LD      A,($4E38)
        LD      C,A
        RRA
        RRA
        CALL    NATIVE_2D39
        LD      A,C
        INC     HL

NATIVE_2D39:
        AND     $03
        JR      NZ,NATIVE_2D4F
        LD      A,(HL)
        AND     A
        RET     Z
        CP      $01
        RET     Z
        CP      $FF
        RET     Z
        RLA
        LD      A,$01
        JR      C,NATIVE_2D4D
        LD      A,$FF

NATIVE_2D4D:
        JR      NATIVE_2D60

NATIVE_2D4F:
        DEC     A
        LD      A,(HL)
        RLA
        JR      NZ,NATIVE_2D5B
        CALL    NC,NATIVE_2D57

NATIVE_2D57:
        LD      A,$FF
        JR      NATIVE_2D60

NATIVE_2D5B:
        CALL    C,NATIVE_2D5E

NATIVE_2D5E:
        LD      A,$01

NATIVE_2D60:
        ADD     A,(HL)
        CP      $21
        JR      C,NATIVE_2D68
        CP      $E0
        RET     C

NATIVE_2D68:
        LD      (HL),A
        RET
        DB      $21,$42,$40,$11,$F8,$3C,$CD,$D8,$36,$21,$46,$40,$11,$04,$3D,$CD ; $2D6A
        DB      $D8,$36,$21,$0C,$40,$11,$E8,$3C,$CD,$D8,$36,$CD,$46,$31,$1E,$20 ; $2D7A
        DB      $01,$04,$82 ; $2D8A

NATIVE_2D8D:
        DI
        RST     $38
        DB      $36
        RET

NATIVE_2D91:
        RST     $10
        LD      BC,$C208
        LD      DE,$0280
        LD      IX,$020D
        CALL    NATIVE_2D8D
        RST     $18
        RST     $38
        DB      INDEXB+1
        DW      $4F3B
        LD      C,$0C
        JR      NATIVE_2D8D
        DB      $CD,$BC,$2D ; $2DA8

NATIVE_2DAB:
        CALL    $31EB
        LD      E,$70
        LD      C,$08
        AND     $0F
        OR      $30
        LD      D,$00
        DI
        RST     $38
        DB      $32
        RET
        DB      $CD,$EB,$31,$1F,$1F,$1F,$1F,$1E,$60,$0E,$0C,$18,$E9,$32,$D8,$4F ; $2DBC
        DB      $FD,$21,$38,$4E,$FD,$36,$02,$04,$FD,$36,$04,$0F,$FD,$36,$05,$02 ; $2DCC
        DB      $AF,$32,$1F,$4F,$32,$20,$4F,$FD,$77,$00,$3A,$1E,$4F,$CB,$57,$20 ; $2DDC
        DB      $07,$FD,$36,$00,$A0,$CD,$AB,$31,$C3,$DF,$2F,$CD,$64,$2C,$18,$08 ; $2DEC
        DB      $CD,$AD,$29,$18,$03,$CD,$8C,$25,$DD,$7E,$00,$E6,$C0,$FE,$80,$C0 ; $2DFC

NATIVE_2E0C:
        LD      IY,$4E38
        LD      A,(IY+$00)
        AND     $C0
        CP      $80
        RET     NZ
        LD      A,(IY+$02)
        SUB     C
        ADD     A,H
        CP      L
        RET     NC
        LD      A,(IY+$04)
        SUB     B
        ADD     A,D
        CP      E
        RET     NC

NATIVE_2E26:
        SET     6,(IY+$00)
        LD      (IY+$05),$08
        LD      HL,$4F40
        SET     2,(HL)
        LD      HL,$4F24
        SET     0,(HL)
        RET
        DB      $FD,$CB,$07,$9E,$3A,$1E,$4F,$CB,$67,$C0,$FD,$7E,$02,$FE,$91,$30 ; $2E39
        DB      $DC,$DD,$21,$9A,$4E,$CD,$3C,$24,$CD,$04,$2E,$DD,$21,$CE,$4E,$CD ; $2E49
        DB      $01,$2E,$DD,$21,$DF,$4E,$CD,$01,$2E,$DD,$21,$F0,$4E,$CD,$FC,$2D ; $2E59
        DB      $DD,$21,$07,$4F,$CD,$FC,$2D,$DD,$21,$AC,$4E,$CD,$F7,$2D,$DD,$21 ; $2E69
        DB      $BD,$4E,$CD,$F7,$2D,$FD,$CB,$00,$76,$C8,$E1,$C9,$FD,$36,$06,$08 ; $2E79
        DB      $FD,$35,$05,$F2,$DF,$2F,$FD,$36,$00,$00,$FD,$CB,$07,$FE,$CD,$02 ; $2E89
        DB      $2A,$CD,$46,$31,$3D,$27,$77,$11,$DA,$4F,$3E,$02,$12,$CD,$EB,$31 ; $2E99
        DB      $A7,$C0,$3E,$04,$12,$3A,$1E,$4F,$CB,$6F,$CC,$1E,$2A,$C3,$65,$34 ; $2EA9
        DB      $FD,$21,$38,$4E,$FD,$CB,$07,$7E,$C0,$FD,$7E,$00,$E6,$A0,$FE,$80 ; $2EB9
        DB      $C0,$FD,$CB,$00,$76,$20,$B5,$FD,$CB,$07,$5E,$C4,$39,$2E,$21,$00 ; $2EC9
        DB      $00,$54,$5D,$D9,$FD,$56,$04,$FD,$5E,$02,$21,$1E,$4F,$CB,$66,$28 ; $2ED9
        DB      $53,$7B,$D6,$03,$FE,$03,$30,$12,$7A,$D6,$0E,$FE,$03,$30,$0B,$CB ; $2EE9
        DB      $56,$3E,$05,$20,$02,$3E,$99,$C3,$C9,$2D,$7B,$D6,$04,$F5,$30,$02 ; $2EF9
        DB      $ED,$44,$5F,$7A,$D6,$0F,$F5,$30,$02,$ED,$44,$67,$BB,$F5,$38,$02 ; $2F09
        DB      $63,$5F,$7C,$A7,$28,$0B,$AF,$6F,$57,$CD,$78,$25,$AF,$3C,$19,$38 ; $2F19
        DB      $FC,$6F,$11,$00,$01,$63,$F1,$30,$01,$EB,$F1,$D4,$78,$25,$F1,$D4 ; $2F29
        DB      $36,$30,$18,$48,$7B,$FE,$08,$38,$44,$D6,$2D,$30,$02,$ED,$44,$BB ; $2F39
        DB      $30,$01,$7B,$CD,$6C,$2C,$D9,$3E,$A0,$FD,$96,$02,$4F,$3E,$2D,$FD ; $2F49
        DB      $96,$04,$F5,$30,$02,$ED,$44,$47,$B9,$F5,$38,$02,$41,$4F,$5A,$78 ; $2F59
        DB      $CB,$3F,$28,$10,$81,$0E,$00,$0C,$90,$38,$FC,$41,$7D,$0E,$00,$0C ; $2F69
        DB      $90,$38,$FC,$59,$F1,$38,$01,$EB,$F1,$DC,$78,$25,$D9,$0E,$00,$3A ; $2F79
        DB      $1F,$4F,$CD,$23,$30,$D9,$E5,$D9,$D1,$19,$ED,$5B,$39,$4E,$19,$7C ; $2F89
        DB      $FE,$98,$30,$09,$FD,$BE,$02,$28,$01,$0C,$22,$39,$4E,$3A,$20,$4F ; $2F99
        DB      $CD,$23,$30,$D9,$D5,$D9,$D1,$19,$ED,$5B,$3B,$4E,$19,$7C,$FE,$08 ; $2FA9
        DB      $38,$0D,$FE,$54,$30,$09,$DD,$BE,$04,$28,$01,$0C,$22,$3B,$4E,$0D ; $2FB9
        DB      $F8,$3A,$1E,$4F,$CB,$67,$20,$0E,$FD,$7E,$00,$E6,$0F,$28,$07,$FF ; $2FC9
        DB      $5D,$18,$30,$FD,$77,$05,$FD,$5E,$02,$FD,$56,$04,$FD,$7E,$05,$01 ; $2FD9
        DB      $07,$00,$21,$5E,$3D,$FD,$CB,$00,$76,$28,$16,$F5,$FF,$5D,$11,$30 ; $2FE9
        DB      $83,$FE,$8E,$30,$01,$5F,$7E,$82,$FE,$51,$30,$01,$57,$F1,$21,$6E ; $2FF9
        DB      $3D,$FD,$E5,$DD,$E1,$C3,$81,$27,$FD,$FD,$FD,$FD,$FD,$FF,$01,$03 ; $3009
        DB      $00,$04,$00,$06,$07,$05,$00,$02,$01,$03,$21,$1E,$4F,$CB,$66,$21 ; $3019
        DB      $00,$00,$C0,$A7,$C8,$F2,$3C,$30,$ED,$44,$CD,$3C,$30 ; $3029

NATIVE_3036:
        EX      DE,HL
        CALL    NATIVE_2578
        EX      DE,HL
        RET
        DB      $11,$08,$00,$19,$3D,$20,$FC,$C9 ; $303C

NATIVE_3044:
        LD      HL,$4F24
        LD      A,(HL)
        AND     $F0
        RET     Z
        RLA
        JR      C,NATIVE_3091
        RLA
        LD      DE,$4F40
        JR      C,NATIVE_307E
        RLA
        JR      C,NATIVE_309A
        SET     5,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

NATIVE_305E:
        OUT     ($09),A
        LD      A,$20
        OUT     ($0C),A
        LD      HL,$0168
        LD      DE,$3D12
        LD      C,$13

NATIVE_306C:
        LD      B,$04

NATIVE_306E:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_306E
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,NATIVE_306C
        RET

NATIVE_307E:
        LD      A,(HL)
        AND     $0F
        LD      (HL),A
        EX      DE,HL
        SET     1,(HL)
        CALL    $3E39
        LD      HL,$4FDE
        SET     5,(HL)
        LD      A,$26
        JR      NATIVE_305E

NATIVE_3091:
        RES     7,(HL)
        SET     5,(HL)
        LD      DE,$7D5A
        JR      NATIVE_30A1

NATIVE_309A:
        RES     5,(HL)
        SET     7,(HL)
        LD      DE,$5A7D

NATIVE_30A1:
        LD      C,$02
        JR      Z,$30A7
        LD      C,$06

;*******************************************************************************
; Write D and E to successive output ports.
;*******************************************************************************
WRITE_OUTPUT_PAIR:
        OUT     (C),D
        INC     C
        OUT     (C),E
        RET

NATIVE_30AD:
        PUSH    HL
        SRL     E
        SRL     E
        LD      H,$00
        LD      L,D
        LD      D,H
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        PUSH    HL
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,DE
        POP     DE
        ADD     HL,DE
        EX      DE,HL
        POP     HL
        RET

NATIVE_30C2:
        RST     $10
        CP      $09
        RET     C
        LD      A,$08
        RET

;*******************************************************************************
; Cartridge restart services
;*******************************************************************************

RST08_RANDOM_2BIT:
        RST     $28
        AND     $03
        RET

RST10_READ_PLAYER_STATE:
        LD      HL,$4F2A
        LD      A,(HL)
        RET

RST18_READ_STATE:
        LD      A,($4F2F)
        RET

RST20_INDEX_ADDRESS:
        LD      A,($4F23)

NATIVE_30D9:
        ADD     HL,DE
        DEC     A
        JR      NZ,NATIVE_30D9
        RET

;*******************************************************************************
; Call BIOS RANGED with inline zero argument and return.
;*******************************************************************************

READ_RANDOM:
        RST     $38
        DB      RANGED+1,$00
        RET

;*******************************************************************************
; Iterate player records and call the display helper.
;*******************************************************************************

DISPLAY_PLAYER_RECORDS:
        LD      A,($4FF3)
        PUSH    AF
        CALL    DISPLAY_CHARACTER_SEQUENCE
        POP     AF
        LD      HL,$4F34
        LD      DE,$0110
        LD      BC,$C42C

NATIVE_30F3:
        CALL    NATIVE_3130
        INC     HL
        INC     HL
        PUSH    AF
        LD      A,E
        ADD     A,$18
        LD      E,A
        POP     AF
        DEC     A
        JR      NZ,NATIVE_30F3
        RET

;*******************************************************************************
; Write characters using the BIOS CHRDIS register interface.
;*******************************************************************************

DISPLAY_CHARACTER_SEQUENCE:
        LD      B,A
        LD      DE,$0008
        LD      C,$24
        LD      A,$31

NATIVE_310A:
        RST     $38
        DB      CHRDIS
        PUSH    AF
        LD      A,E
        ADD     A,$20
        LD      E,A
        POP     AF
        INC     A
        DJNZ    NATIVE_310A
        RET

;*******************************************************************************
; Update packed BCD bytes and display the result.
;*******************************************************************************

UPDATE_SCORE:
        CALL    NATIVE_313C
        ADD     HL,DE
        LD      A,C
        ADD     A,(HL)
        DAA
        LD      (HL),A
        INC     HL
        LD      A,B
        ADC     A,(HL)
        DAA
        LD      (HL),A
        CALL    C,NATIVE_314B
        CALL    NATIVE_313C
        ADD     HL,DE
        LD      BC,$C408
        LD      DE,$0148

NATIVE_3130:
        PUSH    IX
        LD      IX,$020D
        DI
        RST     $38
        DB      DISNUM
        POP     IX

;*******************************************************************************
; Read the indexed byte from the player state.
;*******************************************************************************

READ_INDEXED_PLAYER_BYTE:
        RET

NATIVE_313C:
        LD      HL,$4F32

NATIVE_313F:
        RST     $18
        LD      E,A
        LD      D,$00
        ADD     HL,DE
        LD      A,(HL)
        RET

;*******************************************************************************
; Enter the indexed byte read with the alternate RAM base.
;*******************************************************************************

READ_PLAYER_COUNT_BYTE:
        LD      HL,$4F2F
        JR      NATIVE_313F

NATIVE_314B:
        LD      HL,$4F41
        SET     0,(HL)
        LD      B,$05
        JR      NATIVE_3156
        LD      B,$01

NATIVE_3156:
        CALL    $3146
        LD      A,(HL)
        ADD     A,B
        DAA
        LD      (HL),A
        DB      $C3 ; $315D

;*******************************************************************************
; Initialize player flags and display state.
;*******************************************************************************

INITIALIZE_PLAYER_STATE:
        ADD     A,L
        DEC     L
        LD      IX,$4E38
        RES     5,(IX+$00)
        RES     3,(IX+$07)
        RST     $28
        AND     $F8
        OR      $05
        OUT     ($01),A
        CALL    INITIALIZE_VIDEO_ROWS
        CALL    NATIVE_2A1E
        RST     $10
        SUB     $04
        LD      B,$89
        JR      C,NATIVE_318B
        LD      B,$88
        JR      Z,NATIVE_318B
        LD      B,$08
        DEC     A
        JR      Z,NATIVE_318B
        LD      B,$00

NATIVE_318B:
        LD      A,B
        LD      ($4F1E),A
        LD      A,$08
        LD      ($4F24),A
        RST     $10
        INC     A
        SRL     A
        LD      ($4F23),A
        CALL    NATIVE_30C2
        RST     $38
        DB      INDEXB+1
        DW      $31DB
        LD      ($4FD6),A
        CALL    NATIVE_2D91
        JP      NATIVE_268F

;*******************************************************************************
; Update player selection bits and unpack two state nibbles.
;*******************************************************************************

UPDATE_PLAYER_SELECTION:
        RST     $18
        CALL    $31E4
        LD      C,A
        LD      HL,$4F25
        AND     (HL)
        JR      NZ,UNPACK_PLAYER_SELECTION
        LD      A,C
        OR      (HL)
        LD      (HL),A
        CALL    $31EB
        EX      DE,HL
        CALL    $30C2
        LD      B,A
        RLCA
        RLCA
        RLCA
        RLCA
        OR      B
        LD      (DE),A

UNPACK_PLAYER_SELECTION:
        CALL    $31EB
        AND     $0F
        LD      ($4F22),A
        LD      A,(HL)
        RRA
        RRA
        RRA
        RRA
        AND     $0F
        LD      ($4F21),A
        DB      $C3,$A8 ; $31D9

;*******************************************************************************
; PLAYER_SELECTION_VALUES
; Eight packed decimal selection values.
;*******************************************************************************
PLAYER_SELECTION_VALUES:
        DB      $2D,$30,$40,$50,$60,$70,$80,$90

;*******************************************************************************
; Generate a bit mask by rotating carry.
;*******************************************************************************

MAKE_BIT_MASK:
        SBC     A,C
        LD      B,A
        XOR     A
        SCF

NATIVE_31E7:
        RLA
        DJNZ    NATIVE_31E7
        RET

;*******************************************************************************
; Read indexed player flag byte.
;*******************************************************************************

READ_PLAYER_FLAGS:
        RST     $18
        RST     $38
        DB      INDEXB+1
        DW      $4F25
        RET

;*******************************************************************************
; Initialize paired video rows using alternate registers.
;*******************************************************************************

INITIALIZE_VIDEO_ROWS:
        DI
        LD      A,$04
        OUT     ($19),A
        LD      A,$28
        OUT     ($0C),A
        LD      HL,$322A
        PUSH    HL
        LD      HL,$072E
        LD      DE,$FFD7
        EXX
        LD      HL,$0756
        LD      DE,$0027
        LD      A,$FF

NATIVE_320D:
        EX      (SP),HL
        LD      B,(HL)
        INC     HL
        EX      (SP),HL
        EX      AF,AF'
        RST     $28
        RRA
        JR      C,NATIVE_3217
        DEC     B

NATIVE_3217:
        EX      AF,AF'

NATIVE_3218:
        LD      (HL),A
        INC     HL
        LD      (HL),A
        ADD     HL,DE
        EXX
        LD      (HL),A
        INC     HL
        LD      (HL),A
        ADD     HL,DE
        EXX
        DJNZ    NATIVE_3218
        SRL     A
        JR      NZ,NATIVE_320D
        POP     HL
        RET

;*******************************************************************************
; VIDEO_ROW_COUNTS
; Eight row counts used by the paired video-row initialization loop.
;*******************************************************************************
VIDEO_ROW_COUNTS:
        DB      $07,$07,$06,$06,$05,$05,$04,$04

;*******************************************************************************
; Select and initialize an object record.
;*******************************************************************************

INITIALIZE_INDEXED_RECORD:
        LD      E,$01
        JR      NATIVE_3240
        LD      E,$02
        JR      NATIVE_3240
        LD      E,$03
        JR      NATIVE_3240
        LD      E,$04

NATIVE_3240:
        RST     $18
        CP      E
        RET     NZ
        BIT     4,B
        RET     Z
        LD      A,($4F1E)
        BIT     4,A
        RET     NZ
        LD      IY,$4E38
        LD      A,(IY+$00)
        AND     $C0
        CP      $80
        RET     NZ
        CALL    SCAN_OBJECT_RECORDS
        RET     NZ
        LD      HL,$4F42
        SET     1,(HL)
        LD      A,(IY+$05)
        OR      $80
        LD      C,A
        AND     $07
        RST     $38
        DB      INDEXW+1
        DW      $327F
        LD      A,E
        ADD     A,(IY+$02)
        LD      (IX+$01),A
        LD      A,D
        ADD     A,(IY+$04)
        LD      (IX+$02),A
        LD      (IX+$00),C
        RET

;*******************************************************************************
; OBJECT_OFFSET_TABLE
; Eight coordinate-offset pairs.
;*******************************************************************************
OBJECT_OFFSET_TABLE:
        DB      $03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03,$0A,$FD,$0A,$FC,$03,$FC,$FC

;*******************************************************************************
; Scan indexed records and call their update routines.
;*******************************************************************************

SCAN_OBJECT_RECORDS:
        LD      IX,$4E4A
        LD      B,$08
        LD      DE,$000A

NATIVE_3298:
        BIT     7,(IX+$00)
        RET     Z
        ADD     IX,DE
        DJNZ    NATIVE_3298
        RET
        LD      HL,$4E4A
        LD      B,$08

NATIVE_32A7:
        CALL    NATIVE_32C0
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_32A7
        RET
        LD      HL,$4E4D
        LD      B,$08

NATIVE_32B6:
        CALL    $3323
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_32B6
        RET

NATIVE_32C0:
        LD      A,(HL)
        AND     $E0
        CP      $80
        RET     NZ
        PUSH    HL
        LD      A,($4F1E)
        BIT     4,A
        JR      NZ,$330F
        LD      A,(HL)
        AND     $07
        LD      E,A
        LD      D,$00
        PUSH    HL
        BIT     3,(HL)
        LD      HL,$3313
        ADD     HL,DE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        JR      Z,NATIVE_32E5
        SRA     D
        SRA     E

NATIVE_32E5:
        POP     HL
        INC     HL
        LD      A,(HL)
        ADD     A,E
        CP      $A0
        JR      NC,$330F
        LD      (HL),A
        LD      E,A
        INC     HL
        LD      A,(HL)
        ADD     A,D
        CP      $08
        JR      C,$330F
        CP      $5A
        JR      NC,$330F
        LD      (HL),A
        LD      D,A
        INC     HL
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_3305
        INC     HL
        INC     HL
        INC     HL

NATIVE_3305:
        CALL    $27AA

;*******************************************************************************
; Restore HL and set object status bits.
;*******************************************************************************

OBJECT_RESTORE_FLAGS:
        POP     HL
        SET     5,(HL)
        SET     7,(HL)
        POP     HL
        RET
        POP     HL
        SET     6,(HL)
        RET

;*******************************************************************************
; OBJECT_DELTA_TABLE
; Eight signed coordinate-delta pairs.
;*******************************************************************************
OBJECT_DELTA_TABLE:
        DB      $00,$FE,$02,$FE,$02,$00,$02,$02,$00,$02,$FE,$02,$FE,$00,$FE,$FE

;*******************************************************************************
; Update status bits and conditionally invoke the record helper.
;*******************************************************************************

OBJECT_REFRESH_FLAGS:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,OBJECT_SET_MAGIC_POINTER
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,($08)
        CALL    OBJECT_SET_MAGIC_POINTER
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        PUSH    HL
        DEC     HL
        DEC     HL
        DEC     HL
        SET     5,(HL)
        POP     HL
        RET

;*******************************************************************************
; Select descriptor offset and initialize a byte through its pointer.
;*******************************************************************************

OBJECT_SET_MAGIC_POINTER:
        BIT     4,(HL)
        LD      DE,$0003
        JR      Z,NATIVE_3353
        ADD     HL,DE

NATIVE_3353:
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        EX      DE,HL
        LD      (HL),$80
        RET

;*******************************************************************************
; Scan eight ten-byte indexed records.
;*******************************************************************************

OBJECT_SCAN_EIGHT:
        LD      IY,$4E4A
        LD      B,$08

NATIVE_3365:
        PUSH    BC
        CALL    $3372
        POP     BC
        LD      DE,$000A
        ADD     IY,DE
        DJNZ    NATIVE_3365
        RET

;*******************************************************************************
; Test indexed state and update pattern-object flags.
;*******************************************************************************

UPDATE_PATTERN_OBJECT:
        LD      B,(IY+$00)
        BIT     7,B
        RET     Z
        BIT     7,(IY+$03)
        RET     NZ
        BIT     6,B
        JR      NZ,NATIVE_33BD
        BIT     5,B
        RET     Z
        LD      A,(IY+$01)
        CP      $98
        JR      C,NATIVE_33C6
        LD      HL,$4F1E
        BIT     5,(HL)
        JR      NZ,NATIVE_33BD
        LD      A,(IY+$02)
        SUB     $2D
        CP      $02
        JR      NC,NATIVE_33BD
        SET     5,(HL)
        LD      HL,$4F41
        SET     3,(HL)
        LD      BC,$0050
        RST     $30
        CALL    NATIVE_2A1E
        CALL    NATIVE_30C2
        SRL     A
        SUB     $0B
        CPL
        AND     A
        DAA
        LD      ($4FD7),A
        CALL    READ_PLAYER_FLAGS
        AND     A
        CALL    Z,NATIVE_2A02

NATIVE_33BD:
        LD      (IY+$00),$00
        SET     7,(IY+$03)

;*******************************************************************************
; Visit object groups and test coordinate overlap.
;*******************************************************************************

UPDATE_OBJECT_GROUPS:
        RET

NATIVE_33C6:
        LD      IX,$4E9A
        CALL    NATIVE_242A
        CALL    NATIVE_342A
        LD      IX,$4ECE
        CALL    NATIVE_341D
        LD      IX,$4EDF
        CALL    NATIVE_341D
        LD      IX,$4EF0
        CALL    NATIVE_3422
        LD      IX,$4F07
        CALL    NATIVE_3422
        LD      IX,$4EAC
        CALL    NATIVE_3427
        LD      IX,$4EBD
        CALL    NATIVE_3427
        CALL    NATIVE_33BD
        LD      BC,$080B
        LD      IX,$4E38
        LD      A,(IX+$02)
        SUB     (IY+$01)
        ADD     A,B
        CP      C
        RET     NC
        LD      A,(IX+$04)
        SUB     (IY+$02)
        ADD     A,B
        CP      C
        RET     NC
        PUSH    IX
        POP     IY
        JP      NATIVE_2E26

NATIVE_341D:
        CALL    NATIVE_2580
        JR      NATIVE_342A

NATIVE_3422:
        CALL    NATIVE_2999
        JR      NATIVE_342A

NATIVE_3427:
        CALL    NATIVE_2C57

NATIVE_342A:
        BIT     7,(IX+$00)
        RET     Z
        JR      $344A
        LD      IY,$4E4A
        EXX
        LD      B,$08
        LD      DE,$000A

NATIVE_343B:
        EXX
        CALL    $3445
        EXX
        ADD     IY,DE
        DJNZ    NATIVE_343B
        RET

;*******************************************************************************
; Compare coordinate differences and set collision/status bits.
;*******************************************************************************

OBJECT_COMPARE_COORDINATES:
        BIT     7,(IY+$00)
        RET     Z
        LD      A,C
        SUB     (IY+$01)
        ADD     A,H
        CP      L
        RET     NC
        LD      A,B
        SUB     (IY+$02)
        ADD     A,D
        CP      E
        RET     NC
        SET     6,(IY+$00)
        SET     5,(IX+$00)
        RET

NATIVE_3461:
        LD      A,$10
        JR      NATIVE_3466
        DB      $AF ; $3465

NATIVE_3466:
        LD      ($4F24),A
        LD      HL,$4F1E
        SET     4,(HL)
        SET     6,(HL)
        DB      $FF,$51,$02,$F3,$FF,$1D,$98,$00,$08,$5B,$00,$3E,$F4,$D3,$01,$DF ; $3470
        DB      $CD,$E4,$31,$2F,$21,$25,$4F,$A6,$77,$DF,$FF,$5D,$3B,$4F,$32,$23 ; $3480
        DB      $4F,$35,$11,$00,$00,$21,$41,$4F,$20,$13,$23,$E5,$CD,$54,$31,$21 ; $3490
        DB      $1E,$4F,$CB,$D6,$D7,$FE,$09,$D4,$54,$31,$D7,$57,$E1,$CB,$EE,$D7 ; $34A0
        DB      $EB,$47,$AF,$57,$C6,$25,$27,$30,$01,$14,$10,$F8,$6F,$7A,$84,$27 ; $34B0
        DB      $67,$22,$D3,$4F,$44,$4D,$F7,$F3,$3A,$1E,$4F,$CB,$57,$21,$1B,$2B ; $34C0
        DB      $28,$03,$21,$57,$35,$11,$20,$0C,$0E,$64,$FF,$34,$21,$23,$4F,$11 ; $34D0
        DB      $88,$0C,$01,$6C,$01,$28,$0B,$D7,$FE,$0A,$38,$06,$11,$80,$0C,$01 ; $34E0
        DB      $6C,$82,$FF,$36,$FF,$35,$24,$1C,$24,$39,$35,$FF,$35,$24,$2C,$68 ; $34F0
        DB      $44,$35,$FF,$37,$24,$3C,$68,$84,$D3,$4F,$3A,$1E,$4F,$CB,$57,$28 ; $3500
        DB      $1F,$FF,$35,$1C,$52,$2C,$4A,$35,$D7,$FE,$09,$D8,$1E,$7C,$3E,$53 ; $3510
        DB      $FF,$32,$3E,$31,$CD,$2B,$35,$3E,$32,$0E,$28,$1E,$1C,$FF,$32,$C9 ; $3520
        DB      $3A,$38,$4E,$E6,$80,$C2,$DE,$2A,$C9 ; $3530

TEXT_SURRENDERS:
        DB      "SURRENDERS",0

TEXT_BONUS:
        DB      "BONUS",0

TEXT_EXTRA_SHIP:
        DB      "1 EXTRA SHIP",0
        DB      $53,$59,$53,$54,$45,$4D ; $3557

;*******************************************************************************
; Initialize moving-record coordinates and flags.
;*******************************************************************************

INITIALIZE_MOVING_RECORDS:
        NOP
        LD      IX,$4DC0
        LD      B,$10

NATIVE_3564:
        PUSH    BC
        CALL    NATIVE_3574
        CALL    NATIVE_35ED
        POP     BC
        LD      DE,$0015
        ADD     IX,DE
        DJNZ    NATIVE_3564
        RET

NATIVE_3574:
        BIT     7,(IX+$00)
        RET     NZ
        RST     $28
        AND     $7F
        LD      (IX+$04),A
        SUB     $50
        PUSH    AF
        JR      NC,NATIVE_3586
        NEG

NATIVE_3586:
        LD      E,A
        RST     $28
        AND     $3F
        ADD     A,$08
        LD      (IX+$08),A
        SUB     $28
        PUSH    AF
        JR      NC,NATIVE_3596
        NEG

NATIVE_3596:
        CP      E
        JR      C,NATIVE_35A3
        LD      D,E
        CALL    $35CA
        LD      D,A
        LD      HL,$0100
        JR      NATIVE_35AD

NATIVE_35A3:
        LD      D,A
        LD      A,E
        CALL    $35CA
        LD      L,E
        LD      H,A
        LD      DE,$0100

NATIVE_35AD:
        POP     AF
        CALL    C,NATIVE_3036
        LD      (IX+$05),L
        LD      (IX+$06),H
        POP     AF
        CALL    C,NATIVE_2578
        LD      (IX+$01),E
        LD      (IX+$02),D

NATIVE_35C1:
        RST     $08
        JR      Z,NATIVE_35C1
        OR      $80
        LD      (IX+$00),A
        RET
        DB      $ED ; $35CA

;*******************************************************************************
; Shift/add arithmetic using the original register and stack sequence.
;*******************************************************************************

SIGNED_SCALE_HELPER:
        LD      B,H
        LD      C,A
        LD      B,$FF
        LD      E,$00
        LD      H,E
        LD      L,E
        LD      A,$10

NATIVE_35D5:
        EX      DE,HL
        ADD     HL,HL
        EX      DE,HL
        ADC     HL,HL
        PUSH    HL
        ADD     HL,BC
        JR      NC,NATIVE_35E0
        EX      (SP),HL
        INC     DE

NATIVE_35E0:
        POP     HL
        DEC     A
        JR      NZ,NATIVE_35D5
        SRL     E
        SRL     E
        SRL     E
        SRL     E
        RET

NATIVE_35ED:
        BIT     7,(IX+$00)
        RET     Z
        BIT     7,(IX+$0A)
        RET     NZ
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        BIT     7,H
        LD      DE,$0080
        CALL    NZ,NATIVE_2578
        ADD     HL,DE
        LD      (IX+$01),L
        LD      (IX+$02),H
        LD      E,(IX+$03)
        LD      D,(IX+$04)
        ADD     HL,DE
        LD      A,H
        CP      $10
        JR      C,NATIVE_367F
        CP      $90
        JR      NC,NATIVE_367F
        CP      (IX+$04)
        JR      Z,NATIVE_3624
        INC     C

NATIVE_3624:
        LD      (IX+$03),L
        LD      (IX+$04),H
        LD      L,(IX+$05)
        LD      H,(IX+$06)
        BIT     7,H
        LD      DE,$0040
        CALL    NZ,NATIVE_2578
        ADD     HL,DE
        LD      (IX+$05),L
        LD      (IX+$06),H
        LD      E,(IX+$07)
        LD      D,(IX+$08)
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,NATIVE_367F
        CP      $48
        JR      NC,NATIVE_367F
        CP      (IX+$08)
        JR      Z,NATIVE_3655
        INC     C

NATIVE_3655:
        LD      (IX+$07),L
        LD      (IX+$08),H
        DEC     C
        RET     M
        LD      A,($4F11)
        SUB     $51
        CPL
        RRA
        RRA
        RRA
        AND     $0F
        LD      (IX+$09),A
        LD      E,(IX+$04)
        LD      D,(IX+$08)
        LD      A,(IX+$00)
        AND     $03
        LD      BC,$000A
        LD      HL,$3686
        JP      $2781

NATIVE_367F:
        LD      (IX+$00),$00
        DB      $DD,$CB,$0A ; $3683

; Three descriptor pointers.
MOVING_RECORD_DESCRIPTOR_TABLE:
        DW      $C9FE
        DW      $368E
        DW      $3691
        DB      $94,$36,$01

; Descriptor bytes following the three pointer entries.
MOVING_RECORD_DESCRIPTOR_BYTES:
        DB      $01,$40,$01,$01,$80,$01,$01,$C0

;*******************************************************************************
; Decrement a nonzero record counter.
;*******************************************************************************

DECREMENT_RECORD_COUNT:
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_369E
        DEC     (HL)
        RET

NATIVE_369E:
        INC     HL

;*******************************************************************************
; Refresh record flags and handle intercept state.
;*******************************************************************************

REFRESH_RECORD_FLAGS:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,$36C2
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,($08)
        CALL    $36C2
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        SET     3,(HL)

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_36CA
        ADD     HL,DE

NATIVE_36CA:
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        PUSH    DE
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        LD      A,(DE)
        EX      AF,AF'
        LD      A,(DE)
        INC     DE
        SUB     $28
        NEG
        LD      C,A
        LD      A,(DE)
        INC     DE
        EXX
        LD      B,A

NATIVE_36E5:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_36E9:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_36E9
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_36E5
        RET

;*******************************************************************************
; Evaluate relative object coordinates and update its display state.
;*******************************************************************************

UPDATE_RELATIVE_OBJECT:
        LD      IX,$4EF0
        CALL    NATIVE_3700
        LD      IX,$4F07

NATIVE_3700:
        LD      A,(IX+$00)
        LD      B,A
        AND     $C0
        CP      $80
        RET     NZ
        LD      A,(IX+$11)
        AND     $8F
        RET     NZ
        LD      A,B
        RRA
        AND     $06
        ADD     A,$02
        LD      C,A
        LD      IY,$4E38
        LD      A,(IX+$02)
        SUB     (IY+$02)
        LD      E,$00
        JR      NC,NATIVE_372B
        ADD     A,C
        JR      C,NATIVE_372B
        SET     0,E
        NEG

NATIVE_372B:
        LD      D,A
        CP      $22
        JR      NC,NATIVE_3732
        SET     2,E

NATIVE_3732:
        LD      A,(IX+$04)
        SUB     (IY+$04)
        JR      NC,NATIVE_3741
        ADD     A,C
        JR      C,NATIVE_3741
        SET     1,E
        NEG

NATIVE_3741:
        CP      $22
        JR      NC,NATIVE_3747
        SET     3,E

NATIVE_3747:
        LD      B,$80
        EX      AF,AF'
        LD      A,E
        AND     $0C
        CP      $0C
        JR      NZ,NATIVE_3753
        SET     5,B

NATIVE_3753:
        EX      AF,AF'
        SRL     C
        CP      D
        JR      C,NATIVE_378D
        SET     4,B
        LD      A,(IX+$04)
        BIT     1,E
        JR      Z,NATIVE_3771
        ADD     A,C
        ADD     A,C
        ADD     A,$0A
        CP      $53
        JR      C,NATIVE_376C
        RES     5,B

NATIVE_376C:
        CP      $4B
        RET     NC
        JR      NATIVE_3783

NATIVE_3771:
        SUB     $12
        RET     C
        BIT     5,B
        JR      Z,NATIVE_377B
        SUB     $08
        RET     C

NATIVE_377B:
        CP      $08
        JR      NC,NATIVE_3783
        RES     5,B
        ADD     A,$08

NATIVE_3783:
        LD      D,A
        LD      A,(IX+$02)
        ADD     A,C
        BIT     3,E
        LD      E,A
        JR      NATIVE_37AB

NATIVE_378D:
        LD      A,(IX+$02)
        BIT     0,E
        JR      Z,NATIVE_379A
        ADD     A,C
        ADD     A,C
        ADD     A,$0A
        JR      NATIVE_37A2

NATIVE_379A:
        SUB     $12
        BIT     5,B
        JR      Z,NATIVE_37A2
        SUB     $08

NATIVE_37A2:
        CP      $88
        RET     NC
        LD      E,A
        LD      A,(IX+$04)
        ADD     A,C
        LD      D,A

NATIVE_37AB:
        LD      (IX+$15),E
        LD      (IX+$16),D
        PUSH    IX
        POP     HL
        PUSH    BC
        LD      BC,$0011
        ADD     HL,BC
        POP     BC
        PUSH    HL
        CALL    $27AA
        POP     HL
        LD      (HL),B
        RET

;*******************************************************************************
; Advance pattern state and test the intercept register.
;*******************************************************************************

UPDATE_PATTERN_FLAGS:
        LD      A,(HL)
        AND     $07
        JP      Z,NATIVE_37C8
        INC     (HL)

NATIVE_37C8:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,SELECT_PATTERN_RENDER_MODE
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,($08)
        PUSH    HL
        CALL    SELECT_PATTERN_RENDER_MODE
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

;*******************************************************************************
; Select the pattern descriptor and transfer to the row-copy path.
;*******************************************************************************

SELECT_PATTERN_RENDER_MODE:
        BIT     4,(HL)
        JR      Z,NATIVE_37FC
        LD      DE,$3825
        BIT     5,(HL)
        LD      A,$08
        JR      Z,NATIVE_37F2
        LD      A,$10

NATIVE_37F2:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      NATIVE_380F

NATIVE_37FC:
        LD      DE,$381D
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,NATIVE_380B
        LD      C,$24
        LD      A,$04

NATIVE_380B:
        EXX
        LD      B,$02
        EXX

NATIVE_380F:
        EX      AF,AF'
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      A,(HL)
        INC     HL
        LD      H,(HL)
        LD      L,A
        EXX
        JP      $36E5

;*******************************************************************************
; RENDER_MODE_DATA
; Data referenced by the pattern rendering mode selector.
;*******************************************************************************
RENDER_MODE_DATA:
        DB      $A0,$A2,$0A,$08,$0A,$08,$A0,$A2,$20,$20,$80,$80,$20,$20,$80,$20
        DB      $20,$20,$80,$80,$20,$20,$80,$20
        DB      $51,$53 ; $3835

SOUND_REGISTERS_3837:
        DB      $40,$88,$28,$88,$60,$50,$40,$20 ; sound register image

SOUND_STREAM_383F:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3837
        DB      SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB      SND_AUX_COUNTDOWN,$06
        DB      SND_YIELD,$20
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_3850:
        DB      $50,$AA,$38,$00,$20,$80,$FF,$29 ; sound register image

SOUND_REGISTERS_3858:
        DB      $20,$88,$28,$08,$50,$40,$30,$20 ; sound register image

SOUND_STREAM_3860:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3850
        DB      SND_MODULATOR_1,$81,$01,$00,$50,$0A,$17
        DB      SND_AUX_COUNTDOWN,$08
        DB      SND_YIELD,$08
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3858
        DB      SND_MODULATOR_1,$82,$01,$08,$20,$02,$10
        DB      SND_AUX_COUNTDOWN,$04
        DB      SND_YIELD,$70
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_387F:
        DB      $20,$44,$24,$8C,$70,$50,$30,$50 ; sound register image

SOUND_STREAM_3887:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_387F
        DB      SND_MODULATOR_1,$86,$04,$38,$50,$01,$10
        DB      SND_YIELD,$60
        DB      SND_JUMP
        DW      SOUND_STREAM_3887

SOUND_REGISTERS_3897:
        DB      $00,$DD,$3D,$00,$14,$10,$08,$50 ; sound register image

SOUND_STREAM_389F:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3897
        DB      SND_MODULATOR_1,$90,$02,$30,$70,$01,$10
        DB      SND_MODULATOR_2,$80,$01,$00,$70,$01,$17
        DB      SND_YIELD,$70
        DB      SND_CLEAR_PORTS
        DB      SND_YIELD,$FF
        DB      SND_END

SOUND_REGISTERS_38B7:
        DB      $08,$99,$39,$00,$10,$70,$E0,$08 ; sound register image

SOUND_STREAM_38BF:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_38B7
        DB      SND_MODULATOR_1,$80,$01,$09,$20,$01,$17
        DB      SND_AUX_COUNTDOWN,$04
        DB      SND_YIELD,$17
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_STREAM_38D0:
        DB      SND_CLEAR_PORTS
        DB      SND_PORT_10,$1A
        DB      SND_PORT_11,$BD
        DB      SND_PORT_12,$5E
        DB      SND_PORT_16,$FF
        DB      SND_YIELD,$20
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$01
        DB      SND_PORT_16,$FF
        DB      SND_YIELD,$10
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$01
        DB      SND_PORT_16,$FF
        DB      SND_YIELD,$10
        DB      SND_PORT_11,$8D
        DB      SND_PORT_12,$46
        DB      SND_YIELD,$40
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_38F3:
        DB      $20,$88,$18,$00,$89,$87,$85,$20 ; sound register image

SOUND_STREAM_38FB:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_38F3
        DB      SND_AUX_COUNTDOWN,$06
        DB      SND_YIELD,$0C
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_3905:
        DB      $00,$DD,$1D,$00,$55,$44,$33,$30 ; sound register image

SOUND_STREAM_390D:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3905
        DB      SND_MODULATOR_1,$90,$02,$20,$40,$01,$10
        DB      SND_MODULATOR_2,$80,$02,$00,$40,$01,$17
        DB      SND_AUX_COUNTDOWN,$20
        DB      SND_YIELD,$40
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_3925:
        DB      $00,$88,$08,$4C,$50,$48,$40,$14 ; sound register image

SOUND_STREAM_392D:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3925
        DB      SND_MODULATOR_1,$80,$04,$14,$34,$04,$10
        DB      SND_AUX_COUNTDOWN,$06
        DB      SND_YIELD,$20
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_393E:
        DB      $04,$00,$3F,$00,$30,$00,$00,$08 ; sound register image

SOUND_STREAM_3946:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_393E
        DB      SND_MODULATOR_1,$81,$02,$10,$50,$06,$13
        DB      SND_AUX_COUNTDOWN,$04
        DB      SND_YIELD,$08
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_3957:
        DB      $80,$99,$29,$00,$80,$60,$40,$80 ; sound register image

SOUND_STREAM_395F:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3957
        DB      SND_MODULATOR_1,$81,$05,$20,$80,$01,$10
        DB      SND_YIELD,$C0
        DB      SND_YIELD,$C0
        DB      SND_YIELD,$3C
        DB      SND_PORT_15,$3F
        DB      SND_PORT_16,$FF
        DB      SND_PORT_10,$24
        DB      SND_MODULATOR_1,$90,$01,$1C,$28,$01,$17
        DB      SND_YIELD,$96
        DB      SND_MODULATOR_2,$94,$01,$04,$40,$01,$13
        DB      SND_MODULATOR_1,$86,$01,$00,$50,$01,$17
        DB      SND_YIELD,$40
        DB      SND_END

SOUND_REGISTERS_3990:
        DB      $20,$66,$39,$00,$42,$3D,$38,$20 ; sound register image

SOUND_STREAM_3998:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3990
        DB      SND_MODULATOR_1,$80,$01,$20,$40,$02,$10
        DB      SND_AUX_COUNTDOWN,$02
        DB      SND_YIELD,$10
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_39A9:
        DB      $20,$88,$28,$00,$8D,$50,$18,$20 ; sound register image

SOUND_STREAM_39B1:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_39A9
        DB      SND_MODULATOR_1,$80,$01,$20,$40,$02,$10
        DB      SND_MODULATOR_2,$80,$01,$20,$A0,$08,$17
        DB      SND_AUX_COUNTDOWN,$06
        DB      SND_YIELD,$10
        DB      SND_CLEAR_PORTS
        DB      SND_END

SOUND_REGISTERS_39C9:
        DB      $00,$EE,$0E,$00,$7E,$5E,$4A,$1A ; sound register image

SOUND_REGISTERS_39D1:
        DB      $00,$EE,$0E,$00,$A8,$46,$3E,$1A ; sound register image

SOUND_STREAM_39D9:
        DB      SND_CLEAR_PORTS
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_39C9
        DB      SND_YIELD,$20
        DB      SND_PORT_11,$46
        DB      SND_PORT_12,$70
        DB      SND_PORT_13,$8D
        DB      SND_YIELD,$20
        DB      SND_PORT_11,$3E
        DB      SND_PORT_12,$5E
        DB      SND_PORT_13,$96
        DB      SND_YIELD,$30
        DB      SND_PORT_16,$00
        DB      SND_PORT_15,$00
        DB      SND_YIELD,$01
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_39D1
        DB      SND_YIELD,$08
        DB      SND_PORT_11,$2E
        DB      SND_PORT_12,$4A
        DB      SND_PORT_13,$BD
        DB      SND_YIELD,$60
        DB      SND_CLEAR_PORTS
        DB      SND_YIELD,$FF
        DB      SND_END
        DB      $FF ; $3A06

;*******************************************************************************
; PATTERN_3A07
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A07:
        DB      $03,$04 ; Width, height
        DB      $00,$3F,$20                              ; . . . . . 3 3 3 . 2 . .
        DB      $97,$D5,$83                              ; 2 1 1 3 3 1 1 1 2 . . 3
        DB      $9F,$55,$88                              ; 2 1 3 3 1 1 1 1 2 . 2 .
        DB      $00,$3F,$0C                              ; . . . . . 3 3 3 . . 3 .

;*******************************************************************************
; PATTERN_3A15
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A15:
        DB      $03,$04 ; Width, height
        DB      $00,$2A,$08                              ; . . . . . 2 2 2 . . 2 .
        DB      $97,$F5,$8C                              ; 2 1 1 3 3 3 1 1 2 . 3 .
        DB      $97,$D5,$81                              ; 2 1 1 3 3 1 1 1 2 . . 1
        DB      $00,$2A,$30                              ; . . . . . 2 2 2 . 3 . .

;*******************************************************************************
; PATTERN_3A23
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A23:
        DB      $03,$04 ; Width, height
        DB      $00,$15,$03                              ; . . . . . 1 1 1 . . . 3
        DB      $95,$FD,$A0                              ; 2 1 1 1 3 3 3 1 2 2 . .
        DB      $95,$7D,$B0                              ; 2 1 1 1 1 3 3 1 2 3 . .
        DB      $00,$15,$02                              ; . . . . . 1 1 1 . . . 2

;*******************************************************************************
; PATTERN_3A31
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A31:
        DB      $02,$04 ; Width, height
        DB      $30,$FC                                  ; . 3 . . 3 3 3 .
        DB      $8F,$57                                  ; 2 . 3 3 1 1 1 3
        DB      $13,$EB                                  ; . 1 . 3 3 2 2 3
        DB      $2C,$FC                                  ; . 2 3 . 3 3 3 .

;*******************************************************************************
; PATTERN_3A3B
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A3B:
        DB      $02,$04 ; Width, height
        DB      $83,$C0                                  ; 2 . . 3 3 . . .
        DB      $3D,$30                                  ; . 3 3 1 . 3 . .
        DB      $04,$B0                                  ; . . 1 . 2 3 . .
        DB      $E3,$C0                                  ; 3 2 . 3 3 . . .

;*******************************************************************************
; PATTERN_3A45
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A45:
        DB      $01,$04 ; Width, height
        DB      $C8                                      ; 3 . 2 .
        DB      $30                                      ; . 3 . .
        DB      $1B                                      ; . 1 2 3
        DB      $0C                                      ; . . 3 .

;*******************************************************************************
; PATTERN_3A4B
; 1 bytes/row = 4 pixels wide, 3 rows
;*******************************************************************************
PATTERN_3A4B:
        DB      $01,$03 ; Width, height
        DB      $80                                      ; 2 . . .
        DB      $00                                      ; . . . .
        DB      $C0                                      ; 3 . . .

;*******************************************************************************
; PATTERN_3A50
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A50:
        DB      $02,$07 ; Width, height
        DB      $00,$FC                                  ; . . . . 3 3 3 .
        DB      $03,$68                                  ; . . . 3 1 2 2 .
        DB      $0D,$BC                                  ; . . 3 1 2 3 3 .
        DB      $56,$C0                                  ; 1 1 1 2 3 . . .
        DB      $0D,$BC                                  ; . . 3 1 2 3 3 .
        DB      $03,$68                                  ; . . . 3 1 2 2 .
        DB      $00,$FC                                  ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_3A60
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A60:
        DB      $02,$07 ; Width, height
        DB      $FC,$00                                  ; 3 3 3 . . . . .
        DB      $A7,$00                                  ; 2 2 1 3 . . . .
        DB      $F9,$C0                                  ; 3 3 2 1 3 . . .
        DB      $0E,$54                                  ; . . 3 2 1 1 1 .
        DB      $F9,$C0                                  ; 3 3 2 1 3 . . .
        DB      $A7,$00                                  ; 2 2 1 3 . . . .
        DB      $FC,$00                                  ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_3A70
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A70:
        DB      $02,$07 ; Width, height
        DB      $EC,$EC                                  ; 3 2 3 . 3 2 3 .
        DB      $EC,$EC                                  ; 3 2 3 . 3 2 3 .
        DB      $DB,$9C                                  ; 3 1 2 3 2 1 3 .
        DB      $36,$70                                  ; . 3 1 2 1 3 . .
        DB      $0D,$C0                                  ; . . 3 1 3 . . .
        DB      $01,$00                                  ; . . . 1 . . . .
        DB      $01,$00                                  ; . . . 1 . . . .

;*******************************************************************************
; PATTERN_3A80
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A80:
        DB      $02,$07 ; Width, height
        DB      $40,$00                                  ; 1 . . . . . . .
        DB      $13,$F0                                  ; . 1 . 3 3 3 . .
        DB      $09,$6C                                  ; . . 2 1 1 2 3 .
        DB      $34,$F8                                  ; . 3 1 . 3 3 2 .
        DB      $37,$30                                  ; . 3 1 3 . 3 . .
        DB      $3B,$C0                                  ; . 3 2 3 3 . . .
        DB      $0E,$00                                  ; . . 3 2 . . . .

;*******************************************************************************
; PATTERN_3A90
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A90:
        DB      $02,$07 ; Width, height
        DB      $00,$04                                  ; . . . . . . 1 .
        DB      $3F,$10                                  ; . 3 3 3 . 1 . .
        DB      $E5,$80                                  ; 3 2 1 1 2 . . .
        DB      $BC,$70                                  ; 2 3 3 . 1 3 . .
        DB      $33,$70                                  ; . 3 . 3 1 3 . .
        DB      $0F,$B0                                  ; . . 3 3 2 3 . .
        DB      $02,$C0                                  ; . . . 2 3 . . .

;*******************************************************************************
; PATTERN_3AA0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3AA0:
        DB      $02,$07 ; Width, height
        DB      $0E,$00                                  ; . . 3 2 . . . .
        DB      $3B,$C0                                  ; . 3 2 3 3 . . .
        DB      $37,$30                                  ; . 3 1 3 . 3 . .
        DB      $34,$F8                                  ; . 3 1 . 3 3 2 .
        DB      $09,$6C                                  ; . . 2 1 1 2 3 .
        DB      $13,$F0                                  ; . 1 . 3 3 3 . .
        DB      $40,$00                                  ; 1 . . . . . . .

;*******************************************************************************
; PATTERN_3AB0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3AB0:
        DB      $02,$07 ; Width, height
        DB      $02,$C0                                  ; . . . 2 3 . . .
        DB      $0F,$B0                                  ; . . 3 3 2 3 . .
        DB      $33,$70                                  ; . 3 . 3 1 3 . .
        DB      $BC,$70                                  ; 2 3 3 . 1 3 . .
        DB      $E5,$80                                  ; 3 2 1 1 2 . . .
        DB      $3F,$10                                  ; . 3 3 3 . 1 . .
        DB      $00,$04                                  ; . . . . . . 1 .

;*******************************************************************************
; PATTERN_3AC0
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3AC0:
        DB      $01,$04 ; Width, height
        DB      $0B                                      ; . . 2 3
        DB      $07                                      ; . . 1 3
        DB      $07                                      ; . . 1 3
        DB      $0B                                      ; . . 2 3

;*******************************************************************************
; PATTERN_3AC6
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3AC6:
        DB      $01,$04 ; Width, height
        DB      $0E                                      ; . . 3 2
        DB      $06                                      ; . . 1 2
        DB      $06                                      ; . . 1 2
        DB      $0E                                      ; . . 3 2

;*******************************************************************************
; PATTERN_3ACC
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3ACC:
        DB      $02,$04 ; Width, height
        DB      $F0,$A0                                  ; 3 3 . . 2 2 . .
        DB      $C5,$20                                  ; 3 . 1 1 . 2 . .
        DB      $C5,$20                                  ; 3 . 1 1 . 2 . .
        DB      $F0,$A0                                  ; 3 3 . . 2 2 . .

;*******************************************************************************
; PATTERN_3AD6
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AD6:
        DB      $02,$06 ; Width, height
        DB      $A8,$3F                                  ; 2 2 2 . . 3 3 3
        DB      $A8,$3F                                  ; 2 2 2 . . 3 3 3
        DB      $A1,$4F                                  ; 2 2 . 1 1 . 3 3
        DB      $A1,$4F                                  ; 2 2 . 1 1 . 3 3
        DB      $A8,$3F                                  ; 2 2 2 . . 3 3 3
        DB      $A8,$3F                                  ; 2 2 2 . . 3 3 3

;*******************************************************************************
; PATTERN_3AE4
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AE4:
        DB      $02,$06 ; Width, height
        DB      $FC,$2A                                  ; 3 3 3 . . 2 2 2
        DB      $FC,$2A                                  ; 3 3 3 . . 2 2 2
        DB      $F1,$4A                                  ; 3 3 . 1 1 . 2 2
        DB      $F1,$4A                                  ; 3 3 . 1 1 . 2 2
        DB      $FC,$2A                                  ; 3 3 3 . . 2 2 2
        DB      $FC,$2A                                  ; 3 3 3 . . 2 2 2

;*******************************************************************************
; PATTERN_3AF2
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AF2:
        DB      $02,$06 ; Width, height
        DB      $02,$C0                                  ; . . . 2 3 . . .
        DB      $02,$C0                                  ; . . . 2 3 . . .
        DB      $01,$C0                                  ; . . . 1 3 . . .
        DB      $01,$C0                                  ; . . . 1 3 . . .
        DB      $02,$C0                                  ; . . . 2 3 . . .
        DB      $02,$C0                                  ; . . . 2 3 . . .

;*******************************************************************************
; PATTERN_3B00
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3B00:
        DB      $02,$06 ; Width, height
        DB      $03,$80                                  ; . . . 3 2 . . .
        DB      $03,$80                                  ; . . . 3 2 . . .
        DB      $01,$80                                  ; . . . 1 2 . . .
        DB      $01,$80                                  ; . . . 1 2 . . .
        DB      $03,$80                                  ; . . . 3 2 . . .
        DB      $03,$80                                  ; . . . 3 2 . . .

;*******************************************************************************
; PATTERN_3B0E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B0E:
        DB      $01,$04 ; Width, height
        DB      $AF                                      ; 2 2 3 3
        DB      $97                                      ; 2 1 1 3
        DB      $97                                      ; 2 1 1 3
        DB      $AF                                      ; 2 2 3 3

;*******************************************************************************
; PATTERN_3B14
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B14:
        DB      $01,$04 ; Width, height
        DB      $FA                                      ; 3 3 2 2
        DB      $D6                                      ; 3 1 1 2
        DB      $D6                                      ; 3 1 1 2
        DB      $FA                                      ; 3 3 2 2

;*******************************************************************************
; PATTERN_3B1A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B1A:
        DB      $01,$04 ; Width, height
        DB      $2C                                      ; . 2 3 .
        DB      $1C                                      ; . 1 3 .
        DB      $1C                                      ; . 1 3 .
        DB      $2C                                      ; . 2 3 .

;*******************************************************************************
; PATTERN_3B20
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B20:
        DB      $01,$04 ; Width, height
        DB      $38                                      ; . 3 2 .
        DB      $18                                      ; . 1 2 .
        DB      $18                                      ; . 1 2 .
        DB      $38                                      ; . 3 2 .

;*******************************************************************************
; PATTERN_3B26
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B26:
        DB      $01,$02 ; Width, height
        DB      $B0                                      ; 2 3 . .
        DB      $70                                      ; 1 3 . .

;*******************************************************************************
; PATTERN_3B2A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B2A:
        DB      $01,$02 ; Width, height
        DB      $60                                      ; 1 2 . .
        DB      $F0                                      ; 3 3 . .

;*******************************************************************************
; PATTERN_3B2E
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B2E:
        DB      $01,$02 ; Width, height
        DB      $D0                                      ; 3 1 . .
        DB      $E0                                      ; 3 2 . .

;*******************************************************************************
; PATTERN_3B32
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B32:
        DB      $01,$02 ; Width, height
        DB      $F0                                      ; 3 3 . .
        DB      $90                                      ; 2 1 . .

;*******************************************************************************
; PATTERN_3B36
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3B36:
        DB      $02,$08 ; Width, height
        DB      $2A,$A8                                  ; . 2 2 2 2 2 2 .
        DB      $20,$08                                  ; . 2 . . . . 2 .
        DB      $C8,$10                                  ; 3 . 2 . . 1 . .
        DB      $10,$81                                  ; . 1 . . 2 . . 1
        DB      $02,$08                                  ; . . . 2 . . 2 .
        DB      $C4,$30                                  ; 3 . 1 . . 3 . .
        DB      $30,$0C                                  ; . 3 . . . . 3 .
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .

;*******************************************************************************
; PATTERN_3B48
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3B48:
        DB      $02,$06 ; Width, height
        DB      $20,$28                                  ; . 2 . . . 2 2 .
        DB      $C9,$18                                  ; 3 . 2 1 . 1 2 .
        DB      $00,$01                                  ; . . . . . . . 1
        DB      $92,$03                                  ; 2 1 . 2 . . . 3
        DB      $34,$F0                                  ; . 3 1 . 3 3 . .
        DB      $3F,$0C                                  ; . 3 3 3 . . 3 .

;*******************************************************************************
; PATTERN_3B56
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B56:
        DB      $01,$04 ; Width, height
        DB      $88                                      ; 2 . 2 .
        DB      $10                                      ; . 1 . .
        DB      $43                                      ; 1 . . 3
        DB      $3C                                      ; . 3 3 .

;*******************************************************************************
; PATTERN_3B5C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B5C:
        DB      $03,$0A ; Width, height
        DB      $00,$DC,$00                              ; . . . . 3 1 3 . . . . .
        DB      $03,$CF,$00                              ; . . . 3 3 . 3 3 . . . .
        DB      $0F,$F3,$C0                              ; . . 3 3 3 3 . 3 3 . . .
        DB      $3E,$1D,$00                              ; . 3 3 2 . 1 3 1 . . . .
        DB      $FE,$FC,$00                              ; 3 3 3 2 3 3 3 . . . . .
        DB      $FB,$D0,$00                              ; 3 3 2 3 3 1 . . . . . .
        DB      $FA,$FC,$00                              ; 3 3 2 2 3 3 3 . . . . .
        DB      $3E,$91,$00                              ; . 3 3 2 2 1 . 1 . . . .
        DB      $0F,$EC,$00                              ; . . 3 3 3 2 3 . . . . .
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B7C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B7C:
        DB      $03,$0A ; Width, height
        DB      $00,$00,$00                              ; . . . . . . . . . . . .
        DB      $03,$00,$00                              ; . . . 3 . . . . . . . .
        DB      $0F,$03,$C0                              ; . . 3 3 . . . 3 3 . . .
        DB      $3C,$CD,$F0                              ; . 3 3 . 3 . 3 1 3 3 . .
        DB      $E1,$DF,$30                              ; 3 2 . 1 3 1 3 3 . 3 . .
        DB      $EB,$3C,$B0                              ; 3 2 2 3 . 3 3 . 2 3 . .
        DB      $FA,$A6,$C0                              ; 3 3 2 2 2 2 1 2 3 . . .
        DB      $3E,$BF,$00                              ; . 3 3 2 2 3 3 3 . . . .
        DB      $0F,$F0,$00                              ; . . 3 3 3 3 . . . . . .
        DB      $03,$00,$00                              ; . . . 3 . . . . . . . .

;*******************************************************************************
; PATTERN_3B9C
; 3 bytes/row = 12 pixels wide, 9 rows
;*******************************************************************************
PATTERN_3B9C:
        DB      $03,$09 ; Width, height
        DB      $00,$00,$00                              ; . . . . . . . . . . . .
        DB      $00,$DC,$00                              ; . . . . 3 1 3 . . . . .
        DB      $03,$CF,$C0                              ; . . . 3 3 . 3 3 3 . . .
        DB      $00,$76,$70                              ; . . . . 1 3 1 2 1 3 . .
        DB      $00,$5E,$F0                              ; . . . . 1 1 3 2 3 3 . .
        DB      $03,$3A,$B0                              ; . . . 3 . 3 2 2 2 3 . .
        DB      $36,$6B,$C0                              ; . 3 1 2 1 2 2 3 3 . . .
        DB      $08,$FB,$00                              ; . . 2 . 3 3 2 3 . . . .
        DB      $02,$FC,$00                              ; . . . 2 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_3BB9
; 3 bytes/row = 12 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BB9:
        DB      $03,$08 ; Width, height
        DB      $00,$00,$00                              ; . . . . . . . . . . . .
        DB      $03,$BC,$00                              ; . . . 3 2 3 3 . . . . .
        DB      $0E,$AB,$00                              ; . . 3 2 2 2 2 3 . . . .
        DB      $3D,$BA,$C0                              ; . 3 3 1 2 3 2 2 3 . . .
        DB      $37,$CE,$C0                              ; . 3 1 3 3 . 3 2 3 . . .
        DB      $F1,$74,$80                              ; 3 3 . 1 1 3 1 . 2 . . .
        DB      $3C,$0F,$C0                              ; . 3 3 . . . 3 3 3 . . .
        DB      $00,$03,$00                              ; . . . . . . . 3 . . . .

;*******************************************************************************
; PATTERN_3BD3
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD3:
        DB      $01,$04 ; Width, height
        DB      $F4                                      ; 3 3 1 .
        DB      $B8                                      ; 2 3 2 .
        DB      $1F                                      ; . 1 3 3
        DB      $2C                                      ; . 2 3 .

;*******************************************************************************
; PATTERN_3BD9
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD9:
        DB      $01,$04 ; Width, height
        DB      $0C                                      ; . . 3 .
        DB      $53                                      ; 1 1 . 3
        DB      $BE                                      ; 2 3 3 2
        DB      $20                                      ; . 2 . .

;*******************************************************************************
; PATTERN_3BDF
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BDF:
        DB      $01,$04 ; Width, height
        DB      $38                                      ; . 3 2 .
        DB      $F7                                      ; 3 3 1 3
        DB      $1C                                      ; . 1 3 .
        DB      $3B                                      ; . 3 2 3

;*******************************************************************************
; PATTERN_3BE5
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BE5:
        DB      $01,$04 ; Width, height
        DB      $0C                                      ; . . 3 .
        DB      $B6                                      ; 2 3 1 2
        DB      $1C                                      ; . 1 3 .
        DB      $BC                                      ; 2 3 3 .

;*******************************************************************************
; PATTERN_3BEB
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3BEB:
        DB      $02,$05 ; Width, height
        DB      $12,$00                                  ; . 1 . 2 . . . .
        DB      $3B,$40                                  ; . 3 2 3 1 . . .
        DB      $EE,$00                                  ; 3 2 3 2 . . . .
        DB      $1B,$40                                  ; . 1 2 3 1 . . .
        DB      $04,$00                                  ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3BF7
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3BF7:
        DB      $02,$07 ; Width, height
        DB      $24,$80                                  ; . 2 1 . 2 . . .
        DB      $06,$C4                                  ; . . 1 2 3 . 1 .
        DB      $47,$20                                  ; 1 . 1 3 . 2 . .
        DB      $20,$38                                  ; . 2 . . . 3 2 .
        DB      $CC,$E0                                  ; 3 . 3 . 3 2 . .
        DB      $19,$84                                  ; . 1 2 1 2 . 1 .
        DB      $04,$C0                                  ; . . 1 . 3 . . .

;*******************************************************************************
; PATTERN_3C07
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3C07:
        DB      $03,$0A ; Width, height
        DB      $02,$20,$00                              ; . . . 2 . 2 . . . . . .
        DB      $0C,$CC,$80                              ; . . 3 . 3 . 3 . 2 . . .
        DB      $21,$03,$00                              ; . 2 . 1 . . . 3 . . . .
        DB      $04,$00,$90                              ; . . 1 . . . . . 2 1 . .
        DB      $80,$00,$40                              ; 2 . . . . . . . 1 . . .
        DB      $20,$00,$30                              ; . 2 . . . . . . . 3 . .
        DB      $70,$00,$20                              ; 1 3 . . . . . . . 2 . .
        DB      $10,$00,$80                              ; . 1 . . . . . . 2 . . .
        DB      $38,$E4,$40                              ; . 3 2 . 3 2 1 . 1 . . .
        DB      $02,$32,$00                              ; . . . 2 . 3 . 2 . . . .

;*******************************************************************************
; PATTERN_3C27
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C27:
        DB      $01,$04 ; Width, height
        DB      $0C                                      ; . . 3 .
        DB      $11                                      ; . 1 . 1
        DB      $6C                                      ; 1 2 3 .
        DB      $07                                      ; . . 1 3

;*******************************************************************************
; PATTERN_3C2D
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C2D:
        DB      $01,$04 ; Width, height
        DB      $00                                      ; . . . .
        DB      $00                                      ; . . . .
        DB      $0B                                      ; . . 2 3
        DB      $06                                      ; . . 1 2

;*******************************************************************************
; PATTERN_3C33
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C33:
        DB      $02,$05 ; Width, height
        DB      $01,$00                                  ; . . . 1 . . . .
        DB      $E0,$C0                                  ; 3 2 . . 3 . . .
        DB      $40,$40                                  ; 1 . . . 1 . . .
        DB      $C2,$C0                                  ; 3 . . 2 3 . . .
        DB      $04,$00                                  ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3C3F
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C3F:
        DB      $02,$04 ; Width, height
        DB      $04,$00                                  ; . . 1 . . . . .
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $08,$40                                  ; . . 2 . 1 . . .
        DB      $30,$00                                  ; . 3 . . . . . .

;*******************************************************************************
; PATTERN_3C49
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C49:
        DB      $01,$04 ; Width, height
        DB      $00                                      ; . . . .
        DB      $08                                      ; . . 2 .
        DB      $11                                      ; . 1 . 1
        DB      $0C                                      ; . . 3 .

;*******************************************************************************
; PATTERN_3C4F
; 1 bytes/row = 4 pixels wide, 3 rows
;*******************************************************************************
PATTERN_3C4F:
        DB      $01,$03 ; Width, height
        DB      $00                                      ; . . . .
        DB      $03                                      ; . . . 3
        DB      $04                                      ; . . 1 .

;*******************************************************************************
; PATTERN_3C54
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C54:
        DB      $02,$06 ; Width, height
        DB      $00,$30                                  ; . . . . . 3 . .
        DB      $03,$70                                  ; . . . 3 1 3 . .
        DB      $28,$40                                  ; . 2 2 . 1 . . .
        DB      $AD,$F0                                  ; 2 2 3 1 3 3 . .
        DB      $0B,$40                                  ; . . 2 3 1 . . .
        DB      $00,$70                                  ; . . . . 1 3 . .

;*******************************************************************************
; PATTERN_3C62
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C62:
        DB      $02,$06 ; Width, height
        DB      $08,$00                                  ; . . 2 . . . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $2E,$00                                  ; . 2 3 2 . . . .
        DB      $34,$C0                                  ; . 3 1 . 3 . . .
        DB      $5D,$40                                  ; 1 1 3 1 1 . . .
        DB      $CC,$F0                                  ; 3 . 3 . 3 3 . .

;*******************************************************************************
; PATTERN_3C70
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C70:
        DB      $02,$06 ; Width, height
        DB      $D0,$00                                  ; 3 1 . . . . . .
        DB      $1E,$00                                  ; . 1 3 2 . . . .
        DB      $F7,$A0                                  ; 3 3 1 3 2 2 . .
        DB      $12,$80                                  ; . 1 . 2 2 . . .
        DB      $DC,$00                                  ; 3 1 3 . . . . .
        DB      $C0,$00                                  ; 3 . . . . . . .

;*******************************************************************************
; PATTERN_3C7E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C7E:
        DB      $02,$06 ; Width, height
        DB      $F3,$30                                  ; 3 3 . 3 . 3 . .
        DB      $17,$50                                  ; . 1 1 3 1 1 . .
        DB      $31,$C0                                  ; . 3 . 1 3 . . .
        DB      $0B,$80                                  ; . . 2 3 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $02,$00                                  ; . . . 2 . . . .

;*******************************************************************************
; PATTERN_3C8C
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C8C:
        DB      $02,$08 ; Width, height
        DB      $03,$B0                                  ; . . . 3 2 3 . .
        DB      $3F,$DC                                  ; . 3 3 3 3 1 3 .
        DB      $EC,$BC                                  ; 3 2 3 . 2 3 3 .
        DB      $F0,$33                                  ; 3 3 . . . 3 . 3
        DB      $E8,$07                                  ; 3 2 2 . . . 1 3
        DB      $F9,$DF                                  ; 3 3 2 1 3 1 3 3
        DB      $3E,$7C                                  ; . 3 3 2 1 3 3 .
        DB      $0F,$C0                                  ; . . 3 3 3 . . .

;*******************************************************************************
; PATTERN_3C9E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C9E:
        DB      $02,$08 ; Width, height
        DB      $00,$F0                                  ; . . . . 3 3 . .
        DB      $0D,$CC                                  ; . . 3 1 3 . 3 .
        DB      $3C,$DF                                  ; . 3 3 . 3 1 3 3
        DB      $E8,$07                                  ; 3 2 2 . . . 1 3
        DB      $EC,$1B                                  ; 3 2 3 . . 1 2 3
        DB      $EA,$EC                                  ; 3 2 2 2 3 2 3 .
        DB      $3B,$F0                                  ; . 3 2 3 3 3 . .
        DB      $0C,$00                                  ; . . 3 . . . . .

;*******************************************************************************
; PATTERN_3CB0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CB0:
        DB      $02,$07 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $03,$F0                                  ; . . . 3 3 3 . .
        DB      $3D,$F8                                  ; . 3 3 1 3 3 2 .
        DB      $C4,$33                                  ; 3 . 1 . . 3 . 3
        DB      $EC,$0A                                  ; 3 2 3 . . . 2 2
        DB      $3A,$2C                                  ; . 3 2 2 . 2 3 .
        DB      $0B,$F0                                  ; . . 2 3 3 3 . .

;*******************************************************************************
; PATTERN_3CC0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CC0:
        DB      $02,$07 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $0A,$B0                                  ; . . 2 2 2 3 . .
        DB      $3D,$28                                  ; . 3 3 1 . 2 2 .
        DB      $34,$08                                  ; . 3 1 . . . 2 .
        DB      $F0,$2C                                  ; 3 3 . . . 2 3 .
        DB      $37,$F0                                  ; . 3 1 3 3 3 . .
        DB      $0F,$40                                  ; . . 3 3 1 . . .

;*******************************************************************************
; PATTERN_3CD0
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CD0:
        DB      $02,$05 ; Width, height
        DB      $36,$00                                  ; . 3 1 2 . . . .
        DB      $A2,$C0                                  ; 2 2 . 2 3 . . .
        DB      $4C,$40                                  ; 1 . 3 . 1 . . .
        DB      $E2,$80                                  ; 3 2 . 2 2 . . .
        DB      $27,$00                                  ; . 2 1 3 . . . .

;*******************************************************************************
; PATTERN_3CDC
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CDC:
        DB      $02,$05 ; Width, height
        DB      $2D,$00                                  ; . 2 3 1 . . . .
        DB      $44,$80                                  ; 1 . 1 . 2 . . .
        DB      $D5,$C0                                  ; 3 1 1 1 3 . . .
        DB      $84,$40                                  ; 2 . 1 . 1 . . .
        DB      $1E,$00                                  ; . 1 3 2 . . . .

;*******************************************************************************
; PATTERN_3CE8
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CE8:
        DB      $02,$07 ; Width, height
        DB      $01,$00                                  ; . . . 1 . . . .
        DB      $01,$00                                  ; . . . 1 . . . .
        DB      $0D,$C0                                  ; . . 3 1 3 . . .
        DB      $36,$70                                  ; . 3 1 2 1 3 . .
        DB      $DB,$9C                                  ; 3 1 2 3 2 1 3 .
        DB      $EC,$EC                                  ; 3 2 3 . 3 2 3 .
        DB      $EC,$EC                                  ; 3 2 3 . 3 2 3 .

;*******************************************************************************
; PATTERN_3CF8
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CF8:
        DB      $02,$05 ; Width, height
        DB      $1B,$00                                  ; . 1 2 3 . . . .
        DB      $CC,$40                                  ; 3 . 3 . 1 . . .
        DB      $B7,$80                                  ; 2 3 1 3 2 . . .
        DB      $4C,$C0                                  ; 1 . 3 . 3 . . .
        DB      $39,$00                                  ; . 3 2 1 . . . .

;*******************************************************************************
; PATTERN_3D04
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3D04:
        DB      $02,$04 ; Width, height
        DB      $A0,$F0                                  ; 2 2 . . 3 3 . .
        DB      $85,$30                                  ; 2 . 1 1 . 3 . .
        DB      $85,$30                                  ; 2 . 1 1 . 3 . .
        DB      $A0,$F0                                  ; 2 2 . . 3 3 . .

;*******************************************************************************
; PATTERN_FILL_3D0E
; Four FF bytes between graphics records.
;*******************************************************************************
PATTERN_FILL_3D0E:
        DB      $FF,$FF,$FF,$FF

;*******************************************************************************
; Original 19 four-byte bitmap rows.
;*******************************************************************************

BITMAP_BYTES_3D12:
        DB      $01,$55,$54,$00
        DB      $01,$AA,$A4,$00
        DB      $05,$AA,$A5,$00
        DB      $16,$AA,$A9,$40
        DB      $5A,$BF,$EA,$50
        DB      $6A,$BF,$EA,$90
        DB      $6A,$FA,$FA,$90
        DB      $6B,$FA,$FE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$FA,$FE,$90
        DB      $6A,$FA,$FA,$90
        DB      $6A,$BF,$EA,$90
        DB      $5A,$BF,$EA,$50
        DB      $16,$AA,$A9,$40
        DB      $05,$AA,$A5,$00
        DB      $01,$AA,$A4,$00
        DB      $01,$55,$54,$00

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW      PATTERN_3CE8
        DW      PATTERN_3A90
        DW      PATTERN_3A60
        DW      PATTERN_3AB0
        DW      PATTERN_3A70
        DW      PATTERN_3AA0
        DW      PATTERN_3A50
        DW      PATTERN_3A80
        DW      PATTERN_3C27
        DW      PATTERN_3BEB
        DW      PATTERN_3BF7
        DW      PATTERN_3C07
        DW      PATTERN_3BF7
        DW      PATTERN_3BEB
        DW      PATTERN_3C27
        DW      PATTERN_3C2D
        DW      PATTERN_3BD3
        DW      PATTERN_3C54
        DW      PATTERN_3C8C
        DW      PATTERN_3B5C
        DW      PATTERN_3BD9
        DW      PATTERN_3C62
        DW      PATTERN_3C9E
        DW      PATTERN_3B7C
        DW      PATTERN_3BDF
        DW      PATTERN_3C70
        DW      PATTERN_3CB0
        DW      PATTERN_3B9C
        DW      PATTERN_3BE5
        DW      PATTERN_3C7E
        DW      PATTERN_3CC0
        DW      PATTERN_3BB9
        DW      PATTERN_3BF7
        DW      PATTERN_3BEB
        DW      PATTERN_3C27
        DW      PATTERN_3C2D
        DW      PATTERN_3A07
        DW      PATTERN_3A15
        DW      PATTERN_3A23
        DW      PATTERN_3A15
        DW      PATTERN_3A31
        DW      PATTERN_3A3B
        DW      PATTERN_3A45
        DW      PATTERN_3A4B
        DW      PATTERN_3CF8
        DW      PATTERN_3CD0
        DW      PATTERN_3CDC
        DW      PATTERN_3CD0
        DW      PATTERN_3C33
        DW      PATTERN_3C3F
        DW      PATTERN_3C49
        DW      PATTERN_3C4F
        DW      PATTERN_3B26
        DW      PATTERN_3B2E
        DW      PATTERN_3B2A
        DW      PATTERN_3B32
        DW      PATTERN_3B0E
        DW      PATTERN_3B1A
        DW      PATTERN_3B14
        DW      PATTERN_3B20
        DW      PATTERN_3D04
        DW      PATTERN_3AC0
        DW      PATTERN_3ACC
        DW      PATTERN_3AC6
        DW      PATTERN_3AD6
        DW      PATTERN_3AF2
        DW      PATTERN_3AE4
        DW      PATTERN_3B00
        DW      PATTERN_3B36
        DW      PATTERN_3B48
        DW      PATTERN_3B56
        DW      PATTERN_3C2D
; Bank 1
SOUND_EVENT_00:
        DB      $01
        DW      SOUND_STREAM_3887
SOUND_EVENT_01:
        DB      $01
        DW      SOUND_STREAM_3887
SOUND_EVENT_02:
        DB      $03
        DW      SOUND_STREAM_389F
SOUND_EVENT_03:
        DB      $02
        DW      SOUND_STREAM_383F
SOUND_EVENT_04:
        DB      $02
        DW      SOUND_STREAM_38BF
SOUND_EVENT_05:
        DB      $03
        DW      SOUND_STREAM_38D0
SOUND_EVENT_06:
        DB      $02
        DW      SOUND_STREAM_38FB
SOUND_EVENT_07:
        DB      $02
        DW      SOUND_STREAM_383F
; Bank 2
SOUND_EVENT_08:
        DB      $04
        DW      SOUND_STREAM_390D
SOUND_EVENT_09:
        DB      $02
        DW      SOUND_STREAM_392D
SOUND_EVENT_10:
        DB      $02
        DW      SOUND_STREAM_3946
SOUND_EVENT_11:
        DB      $02
        DW      SOUND_STREAM_38BF
SOUND_EVENT_12:
        DB      $02
        DW      SOUND_STREAM_38BF
SOUND_EVENT_13:
        DB      $03
        DW      SOUND_STREAM_38D0
SOUND_EVENT_14:
        DB      $02
        DW      SOUND_STREAM_383F
SOUND_EVENT_15:
        DB      $02
        DW      SOUND_STREAM_383F
; Bank 3
SOUND_EVENT_16:
        DB      $03
        DW      SOUND_STREAM_395F
SOUND_EVENT_17:
        DB      $02
        DW      SOUND_STREAM_3998
SOUND_EVENT_18:
        DB      $02
        DW      SOUND_STREAM_3860
SOUND_EVENT_19:
        DB      $02
        DW      SOUND_STREAM_38BF
SOUND_EVENT_20:
        DB      $02
        DW      SOUND_STREAM_39B1
SOUND_EVENT_21:
        DB      $03
        DW      SOUND_STREAM_39D9
SOUND_EVENT_22:
        DB      $02
        DW      SOUND_STREAM_383F
SOUND_EVENT_23:
        DB      $02
        DW      SOUND_STREAM_383F

;*******************************************************************************
; Sound service entry points
;*******************************************************************************
SOUND_RESET_ENTRY:
        JP      $3F04
SOUND_SELECT_ENTRY:
        JP      $3E3F
SOUND_TICK_ENTRY:
        JP      $3F79

;*******************************************************************************
; Select the pending sound event from three eight-bit event banks.
;*******************************************************************************

SOUND_SELECT_EVENT:
        LD      HL,RAM_SOUND_EVENTS_HIGH
        LD      DE,SOUND_EVENT_16
        PUSH    HL
        CALL    SOUND_SCAN_EVENT_BITS
        POP     HL
        DEC     HL
        LD      DE,SOUND_EVENT_08
        PUSH    HL
        CALL    SOUND_SCAN_EVENT_BITS
        POP     HL
        DEC     HL
        LD      DE,SOUND_EVENT_00
        CALL    SOUND_SCAN_EVENT_BITS
        LD      A,(RAM_SOUND_COUNTDOWN)
        AND     A
        RET     NZ
        JP      SOUND_RESUME

;*******************************************************************************
; Scan the lowest pending bit and compare event priority.
;*******************************************************************************

SOUND_SCAN_EVENT_BITS:
        LD      A,(HL)
        LD      (HL),$00

SOUND_SELECT_3E65:
        SRL     A
        JR      C,SOUND_SELECT_3E6F
        INC     DE
        INC     DE
        INC     DE
        JR      NZ,SOUND_SELECT_3E65
        RET

SOUND_SELECT_3E6F:
        LD      HL,RAM_SOUND_PRIORITY
        PUSH    HL
        LD      A,(HL)
        DEC     A
        JR      NZ,SOUND_SELECT_3E7D
        LD      HL,(RAM_SOUND_STREAM)
        LD      (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_3E7D:
        LD      A,(DE)
        INC     HL
        POP     HL
        CP      (HL)
        RET     C
        JR      NZ,SOUND_SELECT_3E8A
        LD      A,(RAM_SOUND_AUX_COUNTDOWN)
        AND     A
        RET     NZ
        LD      A,(HL)

SOUND_SELECT_3E8A:
        EX      DE,HL
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      B,(HL)
        LD      (RAM_SOUND_STREAM),BC
        LD      (DE),A
        XOR     A
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      (RAM_SOUND_AUX_COUNTDOWN),A
        RET

;*******************************************************************************
; Resume the current sound stream when playback is active.
;*******************************************************************************

SOUND_RESUME:
        LD      A,(RAM_SOUND_PRIORITY)
        AND     A
        RET     Z
        LD      HL,(RAM_SOUND_STREAM)
        EX      DE,HL

; Sound command loop: DE is the command-stream pointer.
; Push the continuation, fetch the command and index its 16-bit target.
;*******************************************************************************
; Fetch a sound command through DE and dispatch via its indexed handler.
;*******************************************************************************

SOUND_COMMAND_LOOP:
        LD      HL,SOUND_COMMAND_LOOP
        PUSH    HL
        LD      A,(DE)
        INC     DE
        LD      HL,SOUND_COMMAND_TABLE
        LD      C,A
        LD      B,$00
        ADD     HL,BC
        ADD     HL,BC
        LD      A,(HL)
        INC     HL
        LD      H,(HL)
        LD      L,A
        JP      (HL)

SOUND_WRITE_PORT_10:
        LD      C,$10
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_11:
        LD      C,$11
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_12:
        LD      C,$12
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_13:
        LD      C,$13
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_14:
        LD      C,$14
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_15:
        LD      C,$15
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_16:
        LD      C,$16
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_17:
        LD      C,$17

SOUND_WRITE_PORT:
        LD      A,(DE)
        INC     DE
        OUT     (C),A
        RET

; Command $0F: absolute stream jump (little-endian address).
SOUND_JUMP_STREAM:
        EX      DE,HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        RET

; Command $0C: set the auxiliary countdown.
SOUND_SET_AUX_COUNTDOWN:
        LD      A,(DE)
        LD      (RAM_SOUND_AUX_COUNTDOWN),A
        INC     DE
        RET

; Command $0D: yield for the specified tick count, saving DE.
SOUND_YIELD:
        POP     HL
        LD      A,(DE)
        LD      (RAM_SOUND_COUNTDOWN),A
        INC     DE
        EX      DE,HL
        LD      (RAM_SOUND_STREAM),HL
        RET

; Command $0E: exit the current stream; restore the saved stream if any.
SOUND_END_STREAM:
        POP     HL
        LD      HL,(RAM_SOUND_SAVED_STREAM)
        LD      A,H
        OR      L
        LD      (RAM_SOUND_PRIORITY),A
        RET     Z
        LD      (RAM_SOUND_STREAM),HL
        LD      A,$01
        LD      (RAM_SOUND_PRIORITY),A
        RET

; Clear playback state and hardware. Separate native entry.
SOUND_RESET:
        CALL    SOUND_CLEAR_PORTS
        LD      (RAM_SOUND_PRIORITY),A
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      H,A
        LD      L,A
        LD      (RAM_SOUND_SAVED_STREAM),HL
        RET

; Command $08: output eight bytes from the specified ROM address.
SOUND_WRITE_BLOCK:
        LD      BC,$0818
        LD      A,(DE)
        INC     DE
        LD      L,A
        LD      A,(DE)
        INC     DE
        LD      H,A
        OTIR
        RET

; Command $09: disable modulators and clear eight sound registers.
SOUND_CLEAR_PORTS:
        XOR     A
        LD      (RAM_SOUND_MODULATOR_1),A
        LD      (RAM_SOUND_MODULATOR_2),A
        LD      BC,$0818
SOUND_CLEAR_LOOP:
        OUT     (C),A
        DJNZ    SOUND_CLEAR_LOOP
        RET

; Commands $0A/$0B: configure an eight-byte modulator record.
SOUND_SETUP_MODULATOR_1:
        LD      HL,RAM_SOUND_MODULATOR_1
        JR      SOUND_SETUP_MODULATOR

SOUND_SETUP_MODULATOR_2:
        LD      HL,RAM_SOUND_MODULATOR_2
SOUND_SETUP_MODULATOR:
        CALL    SOUND_COPY_BYTE
        BIT     2,A
        JR      Z,SOUND_MODULATOR_CONTINUE
        LD      A,$FF
        LD      (RAM_SOUND_COUNTDOWN),A
SOUND_MODULATOR_CONTINUE:
        LD      (HL),$01
        INC     HL
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        LD      (HL),$00
        INC     HL
SOUND_COPY_BYTE:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        RET

; Sixteen little-endian sound command handler addresses.
;*******************************************************************************
; Little-endian native handler addresses indexed by sound command.
;*******************************************************************************

SOUND_COMMAND_TABLE:
        DW      SOUND_WRITE_PORT_10 ; command $00
        DW      SOUND_WRITE_PORT_11 ; command $01
        DW      SOUND_WRITE_PORT_12 ; command $02
        DW      SOUND_WRITE_PORT_13 ; command $03
        DW      SOUND_WRITE_PORT_14 ; command $04
        DW      SOUND_WRITE_PORT_15 ; command $05
        DW      SOUND_WRITE_PORT_16 ; command $06
        DW      SOUND_WRITE_PORT_17 ; command $07
        DW      SOUND_WRITE_BLOCK ; command $08
        DW      SOUND_CLEAR_PORTS ; command $09
        DW      SOUND_SETUP_MODULATOR_1 ; command $0A
        DW      SOUND_SETUP_MODULATOR_2 ; command $0B
        DW      SOUND_SET_AUX_COUNTDOWN ; command $0C
        DW      SOUND_YIELD ; command $0D
        DW      SOUND_END_STREAM ; command $0E
        DW      SOUND_JUMP_STREAM ; command $0F

; Periodic sound update and modulator service.

;*******************************************************************************
; Service the playback countdowns and both modulation records.
;*******************************************************************************

SOUND_TICK:
        LD      A,(RAM_SOUND_PRIORITY)
        AND     A
        RET     Z
        LD      HL,RAM_SOUND_AUX_COUNTDOWN
        LD      A,(HL)
        AND     A
        CALL    NZ,SOUND_DEC_AUX
        INC     HL
        LD      A,(HL)
        AND     A
        RET     Z
        DEC     (HL)
        LD      HL,RAM_SOUND_MODULATOR_1
        CALL    SOUND_UPDATE_MODULATOR
        LD      HL,RAM_SOUND_MODULATOR_2

;*******************************************************************************
; Update one modulation record and write its selected sound port.
;*******************************************************************************

SOUND_UPDATE_MODULATOR:
        BIT     7,(HL)
        RET     Z
        LD      C,(HL)
        LD      E,L
        LD      D,H
        BIT     2,C
        CALL    NZ,SOUND_HOLD_COUNTDOWN
        INC     HL
        DEC     (HL)
        RET     NZ
        PUSH    DE
        INC     HL
        LD      A,(HL)
        DEC     HL
        LD      (HL),A
        INC     HL
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      A,D
        SUB     E
        CP      (HL)
        JR      NC,SOUND_3FB4
        LD      (HL),$01

SOUND_3FB4:
        LD      A,(HL)
        BIT     0,C
        JR      Z,SOUND_3FBB
        NEG

SOUND_3FBB:
        INC     HL
        BIT     4,C
        JR      NZ,SOUND_3FEB
        ADD     A,(HL)
        LD      (HL),A
        LD      B,E
        CP      E
        JR      C,SOUND_3FD0
        LD      B,D
        CP      D
        JR      NC,SOUND_3FD0

SOUND_3FCA:
        INC     HL
        LD      C,(HL)
        OUT     (C),A
        POP     DE
        RET

SOUND_3FD0:
        BIT     1,C
        JR      Z,SOUND_3FDB
        LD      A,C
        XOR     $01
        EX      (SP),HL
        LD      (HL),A
        EX      (SP),HL
        LD      C,A

SOUND_3FDB:
        BIT     0,C
        LD      (HL),D
        JR      NZ,SOUND_3FE1
        LD      (HL),E

SOUND_3FE1:
        LD      A,B
        BIT     3,C
        JR      Z,SOUND_3FE9
        DEC     HL
        INC     (HL)
        INC     HL

SOUND_3FE9:
        JR      SOUND_3FCA

SOUND_3FEB:
        LD      A,D
        SUB     E
        LD      B,A
        LD      A,R

SOUND_3FF0:
        SUB     B
        JP      NC,SOUND_3FF0
        ADD     A,B
        ADD     A,E
        JR      SOUND_3FCA

SOUND_HOLD_COUNTDOWN:
        LD      A,$02
        LD      (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC     (HL)
        RET
