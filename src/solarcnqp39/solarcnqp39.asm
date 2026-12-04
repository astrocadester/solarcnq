;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE 39 CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3EA5
; Original   : solarcnqp39.bin — SHA-1 eba87f0296ff0759eb25a094ea98fd05d9eb91b6
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0025
;
; Native Z80 instructions, named routines, sound command records and ROM data.
; Unclassified byte records retain original addresses for further RE.
;*******************************************************************************
        INCLUDE "HVGLIB.H"

; Original sound RAM addresses; no storage allocated.
RAM_SOUND_EVENTS_MIDDLE            EQU $4F41
RAM_SOUND_EVENTS_LOW               EQU $4F40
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

;*******************************************************************************
; Clear parameter RAM, prompt for players and ships, initialize selections and display player values.
;*******************************************************************************

CONFIGURE_GAME_PARAMETERS:
        RST     $38
        DB      FILL+1,$00,$4F,$B0,$00,$00
        LD      DE,$20C1
        RST     $38
        DB      GETPAR+1,$A9,$20
        LD      BC,$4FF3
        LD      A,(HL)
        DEC     A
        CP      $04
        JR      NC,$202A
        RST     $38
        DB      GETPAR+1,$B6,$20
        LD      BC,$4F2F
        LD      A,($4FF3)
        LD      B,A
        LD      A,(HL)
        AND     A
        JR      Z,$2037
        INC     HL
        LD      (HL),A
        DJNZ    $2046
        RST     $38
        DB      STRDIS+1,$38,$20,$05,$B6,$20
        RST     $38
        DB      STRDIS+1,$30,$30,$45,$B4,$20
        RST     $38
        DB      STRDIS+1,$40,$20,$2C,$57,$35
        LD      A,$31
        EX      AF,AF'
        LD      D,$30
        LD      HL,$4F2B
        LD      A,($4FF3)
        LD      B,A
        LD      C,$09
        PUSH    BC
        PUSH    HL
        LD      E,$00
        LD      HL,$2B14
        SYSTEM  STRDIS
        LD      E,$38
        EX      AF,AF'
        SYSTEM  CHRDIS
        INC     A
        EX      AF,AF'
        LD      B,$01
        POP     HL
        PUSH    HL
        LD      E,$58
        SYSTEM  GETNUM
        LD      A,(HL)
        AND     A
        JR      NZ,$208F
        LD      E,$58
        SYSTEM  DISNUM
        JR      $2081
        DEC     (HL)
        POP     HL
        POP     BC
        INC     HL
        LD      A,D
        ADD     A,$08
        LD      D,A
        DJNZ    $206D
        RST     $38
        DB      PAWS+1,$2D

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
        OUT     (INFBK),A
        LD      A,$B6
        OUT     (INLIN),A
        RET

;*******************************************************************************
; Write video timing values $1C and $90.
;*******************************************************************************

SET_VIDEO_TIMING_B:
        LD      A,$1C
        OUT     (INFBK),A
        LD      A,$90
        OUT     (INLIN),A
        RET

;*******************************************************************************
; Write video timing values $1E and $C8.
;*******************************************************************************

SET_VIDEO_TIMING_C:
        LD      A,$1E
        OUT     (INFBK),A
        LD      A,$C8
        OUT     (INLIN),A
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
        OUT     (HORCB),A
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
        OUT     (HORCB),A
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
        OUT     (COL0L),A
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
        OUT     (XPAND),A
        LD      A,(DE)
        AND     $03
        OR      $28
        OUT     (MAGIC),A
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
        JR      C,SERVICE_FRAME_RECORDS
        LD      HL,$4EB1
        CALL    $3697
        LD      HL,$4ED3
        CALL    $3697
        LD      HL,$4F01
        CALL    $37C1
        LD      HL,$4F0C
        CALL    $3697
        JP      SERVICE_FRAME_OBJECTS

SERVICE_FRAME_RECORDS:
        CALL    CHECK_DISPLAY_UPDATE_FLAGS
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

SERVICE_FRAME_OBJECTS:
        CALL    $32A2
        CALL    UPDATE_PLAYER_AXIS_VALUE

FRAME_SOUND_TICK:
        CALL    $3E3C
        JP      $0200

GAME_ENTRY:
        RST     $18
        SYSSUK  INDEXB
        DW      $4F3B
        LD      A,(HL)
        AND     A
        JP      NZ,UPDATE_SELECTED_PLAYER_VALUE
        EX      DE,HL
        RST     $18
        SYSSUK  INDEXB
        DW      $4F2A
        INC     A
        DAA
        LD      ($4F2A),A
        LD      (HL),A
        INC     A
        AND     $FE
        CP      $05
        JR      C,STORE_LIMITED_VALUE
        LD      A,$04

STORE_LIMITED_VALUE:
        LD      (DE),A

;*******************************************************************************
; Initialize video, palette and game display through the BIOS macro interpreter.
;*******************************************************************************

INITIALIZE_GAME_DISPLAY_UPI:
        SYSTEM  INTPC
        DB      SETOUT+1
        DB      $B0,$00,$08
        DB      COLSET+1
        DW      $2340
        DB      RCALL+1
        DW      $20DA
        DB      RCALL+1
        DW      $2A78
        DB      RECTAN+1
        DB      $00,$00,$A0,$58,$AA
        DB      RECTAN+1
        DB      $10,$08,$80,$40,$00
        DB      STRDIS+1
        DB      $3C,$4B,$2C
        DW      $22EE
        DB      RECTAN+1
        DB      $28,$54,$3C,$04,$00
        DB      RECTAN+1
        DB      $64,$54,$14,$04,$FF
        DB      STRDIS+1,$00,$10,$06
        DW      $22F4
        DB      STRDIS+1,$98,$10,$0E
        DW      $2300
        DB      RCALL+1
        DW      $27C3
        DB      RCALL+1
        DW      $30E2
        DB      SETB+1,$01
        DW      RAM_SOUND_EVENTS_HIGH
        DB      COLSET+1
        DW      $2591
        DB      DISNUM+1,$00,$4A,$4E,$81
        DW      $4F2F

;*******************************************************************************
; Display selected value, set video ports, service input and sound in foreground.
;*******************************************************************************

        DB      XINTC

SERVICE_GAME_FOREGROUND:
        RST     $10
        LD      DE,$4A84
        LD      BC,$826C
        SYSTEM  DISNUM
        LD      A,$A2
        OUT     (COL0R),A
        LD      A,$D1
        OUT     (COL1R),A
        CALL    $27F8
        EI      
        RST     $38
        DB      SENTRY+1,$40,$23
        SYSSUK  DOIT
        DW      SECONDARY_DOIT_TABLE
        CALL    $22DB
        CALL    $3E39
        CALL    $355E
        JR      $22C4
        CALL    $22E5
        RET     Z
        LD      HL,$4FDE
        SET     7,(HL)
        RET     

READ_TRIGGER_INPUT:
        RST     $18
        ADD     A,$0F
        LD      C,A
        IN      A,(C)
        BIT     4,A
        RET

TEXT_SPEED:
        DB      "SPEED",0

;*******************************************************************************
; Display text with embedded character spacing controls.
;*******************************************************************************

TEXT_PLAYER_SYSTEM_SPACED:
        DB      $50,$13,$4C,$13,$41,$13,$59,$13
        DB      $45,$13,$52,$00,$53,$13,$59,$13
        DB      $53,$13,$54,$13,$45,$13,$4D,$00

UPDATE_SELECTED_PLAYER_VALUE:
        RST     $18
        SYSSUK  INDEXB
        DW      $4F2A
        LD      ($4F2A),A

;*******************************************************************************
; Foreground event dispatch and recurring object processing.
;*******************************************************************************

GAME_EVENT_LOOP:
        SYSSUK  MCALL
        DW      $2A3D
        LD      A,$01
        CALL    RESET_PLAYER_OBJECT

FOREGROUND_GAME_LOOP:
        EI
        CALL    CHECK_TRIGGER_WAIT_FLAG
        CALL    $335F
        SYSSUK  SENTRY
        DW      $2340
        SYSSUK  DOIT
        DW      GAME_DOIT_TABLE
        CALL    CHECK_PLAYER_OBJECT_STATE
        CALL    $3E39
        CALL    UPDATE_SECONDARY_OBJECT_PAIR
        CALL    UPDATE_PRIMARY_OBJECT
        CALL    UPDATE_TRACKED_OBJECT_PAIR
        CALL    $2869
        JR      FOREGROUND_GAME_LOOP

;*******************************************************************************
; Eight zero bytes between foreground loop and object routine.
;*******************************************************************************

EVENT_LOOP_PADDING:
        DB      $00,$00,$00,$00,$00,$00,$00,$00

;*******************************************************************************
; Update indexed object position, bounds and state.
;*******************************************************************************

UPDATE_PRIMARY_OBJECT:
        LD      IX,$4E9A
        LD      B,(IX+$00)
        BIT     7,B
        RET     Z
        LD      C,(IX+$07)
        BIT     7,C
        RET     NZ
        BIT     6,B
        JP      NZ,ADVANCE_TRACKER_PHASE
        BIT     5,B
        JP      NZ,SIGNAL_TRACKER_EVENT
        BIT     3,C
        JP      NZ,SIGNAL_TRACKER_EVENT
        LD      A,($4F24)
        RRA
        JP      C,DEACTIVATE_TRACKER
        LD      C,$00
        LD      A,B
        LD      DE,$0000
        AND     $0C
        JR      Z,UPDATE_TRACKER_X
        CALL    READ_OBJECT_DIRECTION
        BIT     3,B
        CALL    NZ,$2578

UPDATE_TRACKER_X:
        LD      L,(IX+$02)
        LD      H,(IX+$03)
        RST     $20
        LD      A,H
        CP      (IX+$03)
        JR      Z,CHECK_TRACKER_X_LIMITS
        INC     C

CHECK_TRACKER_X_LIMITS:
        SUB     $06
        CP      $92
        JR      NC,DEACTIVATE_TRACKER
        LD      (IX+$02),L
        LD      (IX+$03),H
        CALL    READ_OBJECT_DIRECTION
        BIT     4,B
        CALL    NZ,$2578
        LD      L,(IX+$04)
        LD      H,(IX+$05)
        RST     $20
        LD      A,H
        CP      (IX+$05)
        JR      Z,CHECK_TRACKER_Y_LIMITS
        INC     C

CHECK_TRACKER_Y_LIMITS:
        SUB     $09
        CP      $48
        JR      NC,DEACTIVATE_TRACKER
        LD      (IX+$04),L
        LD      (IX+$05),H
        DEC     C
        RET     M
        INC     (IX+$01)

PREPARE_TRACKER_PATTERN:
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      A,B
        AND     $03
        BIT     6,(IX+$00)
        LD      HL,$3D9E
        JR      NZ,DRAW_TRACKER_PATTERN
        LD      HL,$3D7E
        LD      B,A
        LD      A,(IX+$01)
        AND     $0C
        OR      B

DRAW_TRACKER_PATTERN:
        LD      BC,$0007
        JP      $2781

ADVANCE_TRACKER_PHASE:
        RES     3,(IX+$07)
        LD      (IX+$06),$03
        INC     (IX+$00)
        BIT     2,(IX+$00)
        JR      Z,PREPARE_TRACKER_PATTERN

DEACTIVATE_TRACKER:
        LD      (IX+$00),$00
        SET     7,(IX+$07)
        RET

SIGNAL_TRACKER_EVENT:
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     2,(HL)
        LD      A,B
        AND     $03
        SYSSUK  INDEXB
        DW      $245F
        LD      B,$00
        LD      C,A
        RST     $30
        CALL    $242A
        CALL    $3431
        CALL    READ_OBJECT_PATTERN_POINTER
        CALL    $2E0C
        LD      (IX+$00),$C0
        JR      PREPARE_TRACKER_PATTERN

;*******************************************************************************
; Read direction index from object flags.
;*******************************************************************************

READ_OBJECT_DIRECTION:
        LD      A,B
        AND     $03
        SYSSUK  INDEXB
        DW      $244F
        LD      E,A
        LD      D,$00
        RET

GET_TRACKER_PATTERN:
        LD      A,(IX+$00)
        AND     $03
        SYSSUK  INDEXW
        DW      $2457
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET

;*******************************************************************************
; Select indexed pattern address.
;*******************************************************************************

READ_OBJECT_PATTERN_POINTER:
        LD      A,(IX+$00)
        AND     $03
        SYSSUK  INDEXW
        DW      $2447
        JR      $2433

;*******************************************************************************
; Four indexed direction words.
;*******************************************************************************

OBJECT_DIRECTION_POINTERS:
        DW      $080E
        DW      $0810
        DW      $0812
        DW      $0814

;*******************************************************************************
; Direction masks and indexed coordinate values.
;*******************************************************************************

OBJECT_DIRECTION_VALUES:
        DB      $40,$20,$10,$08,$9C,$9A,$98,$96
        DB      $08,$05,$0A,$07,$0C,$09,$0E,$0B
        DB      $10,$08,$06,$04

;*******************************************************************************
; Update two tracked object records.
;*******************************************************************************

UPDATE_TRACKED_OBJECT_PAIR:
        LD      IX,$4ECE
        CALL    READ_TRACKED_OBJECT_FLAGS
        LD      IX,$4EDF

READ_TRACKED_OBJECT_FLAGS:
        LD      B,(IX+$00)
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,ADVANCE_TRACKED_PHASE
        BIT     5,B
        JP      NZ,SIGNAL_TRACKED_OBJECT_EVENT
        BIT     3,C
        JP      NZ,SIGNAL_TRACKED_OBJECT_EVENT
        LD      A,($4F24)
        RRA
        JP      C,DEACTIVATE_TRACKED_OBJECT
        LD      IY,$4E38
        LD      C,$00
        EXX
        LD      A,(IY+$02)
        SUB     (IX+$02)
        JR      NC,MEASURE_TRACKER_Y_DELTA
        NEG

MEASURE_TRACKER_Y_DELTA:
        LD      D,A
        LD      A,(IY+$04)
        SUB     (IX+$04)
        JR      NC,PREPARE_TRACKING_SCALE
        NEG

PREPARE_TRACKING_SCALE:
        LD      H,A
        LD      L,$28
        LD      E,L

SCALE_HORIZONTAL_DELTA:
        SRL     H
        JR      Z,SCALE_TRACKER_DELTA
        SRL     D
        JR      NZ,SCALE_HORIZONTAL_DELTA

SCALE_VERTICAL_DELTA:
        SRL     L
        SRL     H
        JR      NZ,SCALE_VERTICAL_DELTA
        JR      APPLY_TRACKER_X_DELTA

SCALE_TRACKER_DELTA:
        SRL     E
        SRL     D
        JR      NZ,SCALE_TRACKER_DELTA

APPLY_TRACKER_X_DELTA:
        PUSH    HL
        EXX
        POP     DE
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        LD      A,(IY+$02)
        SUB     H
        CALL    C,$2578
        ADD     A,$04
        CP      $08
        JR      C,APPLY_TRACKER_Y_DELTA
        RST     $20
        LD      A,H
        CP      $A0
        JR      NC,APPLY_TRACKER_Y_DELTA
        CP      (IX+$02)
        JR      Z,STORE_TRACKER_X
        INC     C

STORE_TRACKER_X:
        LD      (IX+$01),L
        LD      (IX+$02),H

APPLY_TRACKER_Y_DELTA:
        EXX
        PUSH    DE
        EXX
        POP     DE
        LD      L,(IX+$03)
        LD      H,(IX+$04)
        LD      A,(IY+$04)
        SUB     H
        CALL    C,$2578
        ADD     A,$02
        CP      $04
        JR      C,HANDLE_TRACKED_BOUNDARY
        RST     $20
        LD      A,H
        CP      (IX+$04)
        JR      Z,CHECK_TRACKED_Y_LIMITS
        INC     C

CHECK_TRACKED_Y_LIMITS:
        SUB     $08
        CP      $4E
        JR      NC,HANDLE_TRACKED_BOUNDARY
        LD      (IX+$03),L
        LD      (IX+$04),H

HANDLE_TRACKED_BOUNDARY:
        DEC     C
        RET     M
        CALL    $2C3E

PREPARE_TRACKED_PATTERN:
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3DB6
        JR      Z,DRAW_TRACKED_PATTERN
        LD      HL,$3DBE

DRAW_TRACKED_PATTERN:
        JP      $2781

ADVANCE_TRACKED_PHASE:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,PREPARE_TRACKED_PATTERN

DEACTIVATE_TRACKED_OBJECT:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

SIGNAL_TRACKED_OBJECT_EVENT:
        LD      B,$10
        CALL    $29EF
        CALL    READ_SELECTION_NIBBLE
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     4,(HL)
        CALL    $2C4C
        CALL    $2580
        CALL    $3431
        CALL    GET_ALTERNATE_PATTERN_COORDINATES
        CALL    $2E0C
        LD      BC,$0009
        RST     $30
        JR      PREPARE_TRACKED_PATTERN

NEGATE_DE:
        LD      A,D
        CPL
        LD      D,A
        LD      A,E
        CPL
        LD      E,A
        INC     DE
        RET

GET_TRACKED_PATTERN_COORDINATES:
        LD      DE,$0609
        LD      H,D
        LD      L,E
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET

GET_ALTERNATE_PATTERN_COORDINATES:
        LD      DE,$080F
        JR      $2583

;*******************************************************************************
; Two four-byte palette records.
;*******************************************************************************

GAME_PALETTES:
        DB      $5A,$7D,$F4,$00,$5A,$7D,$F4,$00

;*******************************************************************************
; UPI event dispatch records: event/dispatch byte and destination word.
;*******************************************************************************

; Event byte: bits 5-0 = SENTRY event, $40 = native call, $80 = macro call.
; No high bits = native jump. ENDx ($C0) terminates the table.
GAME_DOIT_TABLE:
        DB      $54             ; Player 1 trigger changed
        DW      PLAYER_1_TRIGGER
        DB      $55             ; Player 1 joystick changed
        DW      SELECT_DIRECTION_1
        DB      $56             ; Player 2 trigger changed
        DW      PLAYER_2_TRIGGER
        DB      $57             ; Player 2 joystick changed
        DW      SELECT_DIRECTION_2
        DB      $58             ; Player 3 trigger changed
        DW      PLAYER_3_TRIGGER
        DB      $59             ; Player 3 joystick changed
        DW      SELECT_DIRECTION_3
        DB      $5A             ; Player 4 trigger changed
        DW      PLAYER_4_TRIGGER
        DB      $5B             ; Player 4 joystick changed
        DW      SELECT_DIRECTION_4
        DB      $4E             ; Semaphore 5 changed
        DW      INITIALIZE_PLAYER_STATE
        DB      $51             ; Seconds timer expired
        DW      SERVICE_DISPLAY_COUNTDOWN
        DB      $48             ; Counter 7 expired
        DW      LOAD_INTERCEPT_RECORD
        DB      $47             ; Counter 6 expired
        DW      CHECK_OBJECT_INTERACTION
        DB      $06             ; Counter 5 expired (jump)
        DW      CHECK_PLAYER_END
        DB      $45             ; Counter 4 expired
        DW      CLEAR_OBJECT_FLAGS_B
        DB      $44             ; Counter 3 expired
        DW      UPDATE_GAME_STATE_FLAGS
        DB      $43             ; Counter 2 expired
        DW      UPDATE_PENDING_FLAGS
        DB      $0F             ; Semaphore 6 changed (jump)
        DW      GAME_ENTRY
        DB      $50             ; Semaphore 7 changed
        DW      UPDATE_GAME_STATE_FLAGS
        DB      $42             ; Counter 1 expired
        DW      ADVANCE_GAME_STATE
        DB      ENDx

;*******************************************************************************
; Decrement counters, update display and process direction controls.
;*******************************************************************************

SERVICE_DISPLAY_COUNTDOWN:
        RST     $38
        DB      DECCTS+1,$FE
        CALL    $36F5
        LD      A,($4FD7)
        AND     A
        RET     Z
        DI
        RST     $38
        DB      DISNUM+1,$10,$00,$0C,$82
        DW      $4FD7
        RET

SELECT_DIRECTION_1:
        LD      E,$01
        JR      APPLY_DIRECTION
SELECT_DIRECTION_2:
        LD      E,$02
        JR      APPLY_DIRECTION
SELECT_DIRECTION_3:
        LD      E,$03
        JR      APPLY_DIRECTION
SELECT_DIRECTION_4:
        LD      E,$04

APPLY_DIRECTION:
        RST     $18
        CP      E
        RET     NZ
        LD      HL,$4E38
        LD      A,(HL)
        AND     $A0
        CP      $80
        RET     NZ
        LD      A,(HL)
        AND     $F0
        OR      B
        LD      (HL),A
        RET

;*******************************************************************************
; Check remaining player state and display game-over information.
;*******************************************************************************

CHECK_PLAYER_END:
        CALL    $3146
        AND     A
        JR      NZ,ADVANCE_PLAYER
        SYSTEM  INTPC
        DB      RCALL+1
        DW      $2A78
        DB      RCALL+1
        DW      $2ACB
        DB      RCALL+1
        DW      $30E2
        DB      STRDIS+1,$10,$20,$4C
        DW      $264D
        DB      STRDIS+1,$30,$40,$08
        DW      $2B14
        DB      XINTC
        RST     $18
        OR      $30
        LD      E,$68
        SYSTEM  CHRDIS
        RST     $38
        DB      PAWS+1,$00

;*******************************************************************************
; Advance active player and test remaining state.
;*******************************************************************************

ADVANCE_PLAYER:
        LD      B,$04

ADVANCE_PLAYER_LOOP:
        LD      A,($4FF3)
        INC     A
        LD      C,A
        LD      HL,$4F2F
        INC     (HL)
        LD      A,(HL)
        CP      C
        JR      C,CHECK_NEXT_PLAYER
        LD      (HL),$01

CHECK_NEXT_PLAYER:
        CALL    $3146
        AND     A
        JP      NZ,GAME_ENTRY
        DJNZ    ADVANCE_PLAYER_LOOP
        JP      SET_DISPLAY_PORT_07

TEXT_GAME_OVER:
        DB      "GAME OVER",0

;*******************************************************************************
; Update game flags and pending state.
;*******************************************************************************

UPDATE_GAME_STATE_FLAGS:
        LD      HL,$4F24
        SET     6,(HL)
        DI
        CALL    $3044
        LD      HL,$4F1E
        BIT     6,(HL)
        RET     Z
        BIT     2,(HL)
        JP      Z,SELECT_BONUS_DISPLAY_TEXT
        LD      HL,$4FDE
        SET     6,(HL)
        RET

ADVANCE_GAME_STATE:
        LD      A,($4F1E)
        BIT     6,A
        RET     NZ
        LD      HL,$4F23
        INC     (HL)
        LD      A,$15
        LD      ($4FD6),A
        RET
;*******************************************************************************
; Secondary BIOS DOIT event dispatch table.
; Event byte: bits 5-0 = SENTRY event, $40 = native call, $80 = macro call.
; No high bits = native jump. ENDx ($C0) terminates the table.
;*******************************************************************************

SECONDARY_DOIT_TABLE:
        DB      $08             ; Counter 7 expired (jump)
        DW      UPDATE_SELECTED_PLAYER_VALUE
        DB      $10             ; Semaphore 7 changed (jump)
        DW      UPDATE_SELECTED_PLAYER_VALUE
        DB      $51             ; Seconds timer expired
        DW      SERVICE_COUNTER_7
        DB      ENDx

;*******************************************************************************
; Decrement counter 7.
;*******************************************************************************

SERVICE_COUNTER_7:
        RST     $38
        DB      DECCTS+1,$80
        RET

CLEAR_OBJECT_FLAGS_B:
        LD      B,$00

CHECK_PLAYER_ACTIVE:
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
        JP      SET_DISPLAY_MODE_10

;*******************************************************************************
; Select a native target using BIOS INDEXW and jump through HL.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        CALL    $26F7
        RST     $08
        SYSSUK  INDEXW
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
        JP      NZ,CHECK_PLAYER_ACTIVE
        LD      IX,$4E9A
        BIT     7,(IX+$00)
        JP      NZ,CHECK_PLAYER_ACTIVE
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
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
        JR      Z,STORE_OBJECT_FLAGS
        SET     3,A
        JR      C,STORE_OBJECT_FLAGS
        XOR     $0C

STORE_OBJECT_FLAGS:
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
        JP      Z,CHECK_PLAYER_ACTIVE
        LD      IX,$4ECE
        LD      DE,$0011
        LD      C,$08
        CALL    $26E5
        JP      NZ,CHECK_PLAYER_ACTIVE
        CALL    $282E
        RET     NC
        LD      (IX+$04),B
        DEC     (HL)
        LD      (IX+$02),$93
        LD      (IX+$00),$80
        LD      HL,RAM_SOUND_EVENTS_LOW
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
        JR      NZ,SAVE_INDEXED_PATTERN_CONTEXT
        LD      C,$05
        ADD     HL,BC

SAVE_INDEXED_PATTERN_CONTEXT:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    SELECT_RENDER_CONTROL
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

SELECT_RENDER_CONTROL:
        LD      A,($4F24)
        BIT     2,A
        LD      C,$20
        JR      Z,MERGE_RENDER_CONTROL
        LD      C,$10

MERGE_RENDER_CONTROL:
        LD      A,E
        AND     $03
        OR      C
        INC     HL
        LD      (HL),A
        CALL    PREPARE_DISPLAY_ROW_OFFSET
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

INITIALIZE_ROW_LOOP:
        LD      B,$08

RANDOMIZE_ROW_VALUE:
        PUSH    HL
        EXX
        POP     HL
        RST     $28
        AND     $0F
        INC     A
        LD      B,A
        LD      DE,$0028

ADVANCE_ROW_ADDRESS:
        ADD     HL,DE
        DJNZ    ADVANCE_ROW_ADDRESS
        RST     $08
        INC     A
        LD      B,A

WAIT_NONZERO_RANDOM:
        RST     $08
        JR      Z,WAIT_NONZERO_RANDOM

ROTATE_RANDOM_PIXEL:
        RLCA
        RLCA
        DJNZ    ROTATE_RANDOM_PIXEL
        LD      (HL),A
        EXX
        INC     HL
        INC     HL
        INC     HL
        INC     HL
        DJNZ    RANDOMIZE_ROW_VALUE
        LD      DE,$0261
        BIT     0,C
        JR      Z,ADVANCE_DISPLAY_ROW
        DEC     DE
        DEC     DE

ADVANCE_DISPLAY_ROW:
        ADD     HL,DE
        DEC     C
        JR      NZ,INITIALIZE_ROW_LOOP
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
        JP      Z,CHECK_PLAYER_ACTIVE
        LD      IX,$4EF0
        LD      DE,$0017
        LD      C,$80
        CALL    $26E5
        JP      NZ,CHECK_PLAYER_ACTIVE
        CALL    $282E
        RET     NC
        LD      (IX+$04),B
        DEC     (HL)
        LD      HL,RAM_SOUND_EVENTS_HIGH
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
        JR      Z,COMBINE_OBJECT_FLAGS
        LD      B,$26

COMBINE_OBJECT_FLAGS:
        ADD     A,B
        LD      B,A
        LD      C,$82
        LD      A,($4EF0)
        RLA
        JR      NC,TEST_OBJECT_4F07
        LD      A,($4EF2)
        CP      C
        RET     NC

TEST_OBJECT_4F07:
        LD      A,($4F07)
        RLA
        JR      NC,TEST_OBJECT_4ECE
        LD      A,($4F09)
        CP      C
        RET     NC

TEST_OBJECT_4ECE:
        LD      A,($4ECE)
        RLA
        JR      NC,TEST_OBJECT_4EDF
        LD      A,($4ED0)
        CP      C
        RET     NC

TEST_OBJECT_4EDF:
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
        CALL    CHECK_SECONDARY_OBJECT_FLAGS
        LD      IX,$4F07

CHECK_SECONDARY_OBJECT_FLAGS:
        BIT     6,(IX+$11)
        JP      NZ,CLEAR_SECONDARY_INTERCEPT_FLAG
        LD      B,(IX+$00)
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,ADVANCE_SECONDARY_PHASE
        BIT     5,B
        JP      NZ,SELECT_SECONDARY_PATTERN_INDEX
        BIT     3,C
        JP      NZ,SELECT_SECONDARY_PATTERN_INDEX
        LD      A,($4F24)
        RRA
        JP      C,DEACTIVATE_SECONDARY_OBJECT
        LD      IY,$4E38
        LD      C,$00
        LD      A,(IY+$02)
        SUB     (IX+$02)
        JR      NC,MEASURE_SECONDARY_Y_DELTA
        NEG
        SET     0,C

MEASURE_SECONDARY_Y_DELTA:
        LD      E,A
        LD      A,(IY+$04)
        SUB     (IX+$04)
        JR      NC,SELECT_LARGER_DELTA
        NEG
        SET     1,C

SELECT_LARGER_DELTA:
        LD      D,A
        CP      E
        JR      NC,INITIALIZE_DELTA_SCALE
        LD      A,E

INITIALIZE_DELTA_SCALE:
        LD      H,$04

DIVIDE_DELTA_LOOP:
        DEC     H
        SUB     $28
        JR      NC,DIVIDE_DELTA_LOOP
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
        SYSSUK  INDEXB
        DW      $29CA
        LD      L,A
        LD      H,$00
        LD      A,D
        CP      E
        LD      D,H
        LD      E,H
        EX      DE,HL
        JR      C,CHECK_HORIZONTAL_SIGN
        BIT     1,C
        CALL    NZ,NEGATE_DE
        EX      DE,HL
        JR      UPDATE_SECONDARY_X

CHECK_HORIZONTAL_SIGN:
        BIT     0,C
        CALL    NZ,NEGATE_DE

UPDATE_SECONDARY_X:
        PUSH    HL
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        RST     $20
        LD      A,H
        CP      $04
        JR      C,UPDATE_SECONDARY_Y
        CP      $94
        JR      NC,UPDATE_SECONDARY_Y
        CP      (IX+$02)
        JR      Z,STORE_SECONDARY_X
        INC     C

STORE_SECONDARY_X:
        LD      (IX+$01),L
        LD      (IX+$02),H

UPDATE_SECONDARY_Y:
        POP     DE
        LD      L,(IX+$03)
        LD      H,(IX+$04)
        RST     $20
        LD      A,H
        CP      $0C
        JR      C,HANDLE_SECONDARY_BOUNDARY
        CP      $51
        JR      NC,HANDLE_SECONDARY_BOUNDARY
        CP      (IX+$04)
        JR      Z,STORE_SECONDARY_Y
        INC     C

STORE_SECONDARY_Y:
        LD      (IX+$03),L
        LD      (IX+$04),H

HANDLE_SECONDARY_BOUNDARY:
        DEC     C
        RET     M
        CALL    UPDATE_OBJECT_PHASE_BITS

PREPARE_SECONDARY_PATTERN:
        LD      A,(IX+$00)
        AND     $0F
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3DC6
        JR      Z,DRAW_SECONDARY_PATTERN
        LD      HL,$3DE6

DRAW_SECONDARY_PATTERN:
        JP      $2781

ADVANCE_SECONDARY_PHASE:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        BIT     2,(IX+$00)
        JR      Z,PREPARE_SECONDARY_PATTERN

DEACTIVATE_SECONDARY_OBJECT:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

SELECT_SECONDARY_PATTERN_INDEX:
        LD      A,B
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXB
        DW      $2995
        LD      C,A
        LD      B,$00
        RST     $30
        LD      B,$01
        CALL    DECREMENT_PLAYER_VALUE
        CALL    DISPLAY_SELECTION_DIGIT
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     4,(HL)
        CALL    GET_SECONDARY_PATTERN
        CALL    $3431
        CALL    SELECT_ALTERNATE_PATTERN
        CALL    CHECK_PLAYER_INTERCEPT
        CALL    SET_OBJECT_PHASE_40
        JR      $2933

;*******************************************************************************
; OBJECT_INDEX_VALUES
; Four values addressed by the indexed object-state lookup.
;*******************************************************************************
OBJECT_INDEX_VALUES:
        DB      $40,$30,$20,$10

GET_SECONDARY_PATTERN:
        LD      A,(IX+$00)
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXW
        DW      $29C2

LOAD_PATTERN_COORDINATES:
        LD      H,D
        LD      L,E
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET

SELECT_ALTERNATE_PATTERN:
        LD      A,(IX+$00)
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXW
        DW      $29BA
        JR      LOAD_PATTERN_COORDINATES

;*******************************************************************************
; Indexed direction and coordinate values.
;*******************************************************************************

TRACKING_DIRECTION_VALUES:
        DB      $0C,$08,$0E,$08,$10,$08,$12,$08
        DB      $06,$03,$08,$05,$0A,$07,$0C,$09
        DB      $08,$10,$18,$20

CLEAR_SECONDARY_INTERCEPT_FLAG:
        RES     6,(IX+$11)
        LD      C,(IX+$15)
        LD      B,(IX+$16)
        LD      HL,$080D
        LD      DE,$0813
        LD      A,(IX+$11)
        BIT     5,A
        JR      Z,CHECK_INTERCEPT_ORIENTATION
        LD      E,$1B

CHECK_INTERCEPT_ORIENTATION:
        BIT     4,A
        JR      NZ,PROCESS_INTERCEPT
        EX      DE,HL

PROCESS_INTERCEPT:
        JP      CHECK_PLAYER_INTERCEPT

DECREMENT_PLAYER_VALUE:
        CALL    $31EB
        SUB     B
        LD      (HL),A
        RET     NZ
        LD      HL,$4F1E
        BIT     5,(HL)
        JR      NZ,CLEAR_PENDING_DISPLAY_COUNT
        LD      A,$10
        LD      ($4FD7),A
        RET

CLEAR_PENDING_DISPLAY_COUNT:
        XOR     A
        LD      ($4FD7),A
        DI

;*******************************************************************************
; Display pending count and update state bits.
;*******************************************************************************

DISPLAY_PENDING_COUNT:
        RST     $38
        DB      DISNUM+1,$10,$00,$00,$02
        DW      $4FD7
        RET

UPDATE_PENDING_FLAGS:
        LD      HL,$4F1E
        BIT     5,(HL)
        RES     5,(HL)
        JR      NZ,UPDATE_PENDING_DISPLAY
        SET     5,(HL)
UPDATE_PENDING_DISPLAY:
        CALL    $2A06

COPY_PLAYER_DISPLAY_PATTERN:
        LD      HL,$4F24
        SET     3,(HL)
        LD      HL,PLAYER_DISPLAY_DESCRIPTOR
        DI
        JP      $36CB

;*******************************************************************************
; Native pattern copy descriptor at the foreground display entry.
;*******************************************************************************
PLAYER_DISPLAY_DESCRIPTOR:
        DB      $20              ; Magic control
        DW      $06DE            ; Destination
        DW      PATTERN_2A2F     ; Source pattern

PATTERN_2A2F:
        DB      $02,$06 ; Width, height
        DB      $0A,$AA ; . . 2 2 2 2 2 2
        DB      $2A,$AA ; . 2 2 2 2 2 2 2
        DB      $AF,$FE ; 2 2 3 3 3 3 3 2
        DB      $AF,$FE ; 2 2 3 3 3 3 3 2
        DB      $2A,$AA ; . 2 2 2 2 2 2 2
        DB      $0A,$AA ; . . 2 2 2 2 2 2

;*******************************************************************************
; BIOS macro stream for player display.
;*******************************************************************************

PLAYER_DISPLAY_UPI:
        DB      RCALL+1
        DW      $2A78
        DB      RCALL+1
        DW      $20D1
        DB      SETOUT+1
        DB      $B6,$2C,$08
        DB      COLSET+1
        DW      $2591
        DB      RCALL+1
        DW      $2B08
        DB      RCALL+1
        DW      $2A83
        DB      RCALL+1
        DW      $30E2
        DB      RCALL+1
        DW      $2B0E
        DB      RCALL+1
        DW      $2A78
        DB      RCALL+1
        DW      $3126
        DB      RECTAN+1
        DB      $3F,$00,$07,$07,$AA
        DB      DISNUM+1
        DB      $40,$00,$14,$01,$2F,$4F
        DB      RCALL+1
        DW      $2D6A
        DB      SETB+1
        DB      $10,$1E,$4F
        DB      SETB+1
        DB      $10,$24,$4F
        DB      RCALL+1
        DW      $2B08
        DB      MRET

;*******************************************************************************
; Clear framebuffer and enter sound reset service.
;*******************************************************************************

CLEAR_DISPLAY_RAM:
        DI      
        RST     $38
        DB      FILL+1,$00,$40,$25,$0F,$00
        JP      $3E36

;*******************************************************************************
; Display player, planet, ships and extra-ship text through the BIOS.
;*******************************************************************************

DRAW_PLAYER_STATUS_UPI:
        SYSTEM  INTPC
        DB      STRDIS+1
        DB      $58,$16,$24
        DW      $2B14
        DB      DISNUM+1
        DB      $90,$12,$64,$01
        DW      $4F2F
        DB      STRDIS+1
        DB      $28,$16,$2C
        DW      $2B22
        DB      STRDIS+1
        DB      $30,$43,$2C
        DW      $2B1B
        DB      STRDIS+1
        DB      $30,$2D,$28
        DW      $3557
        DB      RCALL+1
        DW      $2ADE

;*******************************************************************************
; Display player status values, draw rectangle and prompt text.
;*******************************************************************************

        DB      XINTC

DRAW_PLAYER_STATUS_VALUES:
        LD      HL,$4F2A
        LD      DE,$2960
        LD      BC,$8268
        SYSTEM  DISNUM
        RST     $18
        RST     $38
        DB      INDEXB+1,$3B,$4F
        LD      DE,$3F70
        LD      BC,$016C
        SYSTEM  DISNUM
        CALL    $3146
        LD      DE,$1200
        LD      BC,$826C
        SYSTEM  DISNUM
        RST     $18
        LD      B,A
        LD      A,$E0
        ADD     A,$28
        DJNZ    $2ACF
        LD      E,A
        LD      D,$00
        LD      A,$AA
        LD      BC,$0718
        SYSTEM  RECTAN
        RET     
        RST     $38
        DB      STRDIS+1,$18,$53,$24,$28,$2B
        RET     

SET_DISPLAY_PORT_07:
        LD      A,$7D
        OUT     (COL3L),A
;*******************************************************************************
; Invoke display helpers in the BIOS UPI interpreter.
;*******************************************************************************

DISPLAY_AND_PAUSE:
        SYSTEM  INTPC
        DB      RCALL+1
        DW      $2A78
        DB      RCALL+1
        DW      $30E2
        DB      PAWS+1,$78
        DB      $78

CHECK_TRIGGER_WAIT_FLAG:
        LD      HL,$4FD8
        BIT     7,(HL)
        RET     Z
        LD      (HL),$99
        CALL    READ_TRIGGER_INPUT
        RET     Z
        LD      (HL),$00
        LD      HL,$4FDE
        SET     7,(HL)

WAIT_TRIGGER_RELEASE:
        CALL    READ_TRIGGER_INPUT
        JR      NZ,WAIT_TRIGGER_RELEASE
        RET

;*******************************************************************************
; Wait for the input condition.
;*******************************************************************************

WAIT_FOR_TRIGGER:
WAIT_FOR_TRIGGER_LOOP:
        CALL    $22E5
        JR      Z,WAIT_FOR_TRIGGER_LOOP
        RET

TEXT_PLAYER:
        DB      "PLAYER",0

TEXT_PLANET:
        DB      "PLANET",0

TEXT_SHIPS:
        DB      "SHIPS",0

TEXT_PULL_TRIGGER:
        DB      "(PULL TRIGGER)",0

;*******************************************************************************
; Initialize a secondary indexed object slot.
;*******************************************************************************

ALLOCATE_SECONDARY_OBJECT:
        SET     3,B
        LD      A,($4F1E)
        BIT     5,A
        JP      NZ,$2691
        LD      IX,$4EAC
        LD      DE,$0011
        LD      C,$01
        CALL    $26E5
        JP      NZ,$2691
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     2,(HL)
        LD      (IX+$04),$2D
        LD      (IX+$02),$8C
        LD      (IX+$00),$80
        JP      C,CHECK_OBJECT_INTERACTION
        JP      LOAD_INTERCEPT_RECORD

;*******************************************************************************
; Update secondary object coordinates and flags.
;*******************************************************************************

UPDATE_SECONDARY_OBJECT_PAIR:
        LD      IX,$4EAC
        CALL    READ_SECONDARY_SLOT_FLAGS
        LD      IX,$4EBD

READ_SECONDARY_SLOT_FLAGS:
        LD      B,(IX+$00)
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,ADVANCE_SLOT_PHASE
        BIT     5,B
        JP      NZ,SIGNAL_SLOT_EVENT
        BIT     3,C
        JP      NZ,SIGNAL_SLOT_EVENT
        LD      A,($4F24)
        RRA
        JP      C,DEACTIVATE_SLOT
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        LD      A,H
        CALL    SCALE_OBJECT_DELTA
        ADD     HL,DE
        LD      DE,$FF80
        ADD     HL,DE
        LD      A,H
        CP      $A0
        JR      NC,DEACTIVATE_SLOT
        CP      (IX+$02)
        JR      Z,STORE_SLOT_X
        INC     C

STORE_SLOT_X:
        LD      (IX+$01),L
        LD      (IX+$02),H
        RST     $10
        CP      $07
        LD      DE,$0040
        JR      C,SELECT_SLOT_Y_DELTA
        LD      E,$60

SELECT_SLOT_Y_DELTA:
        LD      A,(IX+$00)
        AND     $0C
        JR      NZ,APPLY_SLOT_Y_DELTA
        LD      E,D

APPLY_SLOT_Y_DELTA:
        SUB     $04
        CALL    Z,$2578
        LD      L,(IX+$03)
        LD      H,(IX+$04)
        ADD     HL,DE
        LD      A,H
        CP      (IX+$04)
        JR      Z,CHECK_SLOT_Y_LIMITS
        INC     C

CHECK_SLOT_Y_LIMITS:
        SUB     $08
        CP      $4F
        JR      NC,HANDLE_SLOT_BOUNDARY
        LD      (IX+$03),L
        LD      (IX+$04),H

HANDLE_SLOT_BOUNDARY:
        DEC     C
        RET     M
        CALL    $2C3E

PREPARE_SLOT_PATTERN:
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3DA6
        JR      Z,DRAW_SLOT_PATTERN
        LD      HL,$3DAE

DRAW_SLOT_PATTERN:
        JP      $2781

ADVANCE_SLOT_PHASE:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,PREPARE_SLOT_PATTERN

DEACTIVATE_SLOT:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

SIGNAL_SLOT_EVENT:
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     3,(HL)
        CALL    $2C4C
        CALL    $2C57
        CALL    $3431
        CALL    GET_ALTERNATE_SLOT_COORDINATES
        CALL    $2E0C
        LD      BC,$0005
        RST     $30
        JR      PREPARE_SLOT_PATTERN

UPDATE_OBJECT_PHASE_BITS:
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

SET_OBJECT_PHASE_40:
        LD      A,(IX+$00)
        AND     $F0
        OR      $40
        LD      (IX+$00),A
        RET

GET_SLOT_PATTERN_COORDINATES:
        LD      HL,$0D10
        LD      DE,$0508
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET

GET_ALTERNATE_SLOT_COORDINATES:
        LD      HL,$0812
        LD      DE,$080E
        JR      $2C5D

;*******************************************************************************
; Index an arithmetic lookup table.
;*******************************************************************************

SCALE_OBJECT_DELTA:
        EXX
        RRCA
        RRCA
        RRCA
        AND     $1F
        LD      B,A
        CALL    $30C2
        DEC     A
        SRL     A
        ADD     A,B
        SYSSUK  INDEXB
        DW      $2C85
        LD      L,A
        LD      H,$00
        PUSH    HL
        EXX
        POP     DE
        RET

;*******************************************************************************
; Arithmetic lookup values indexed by the object-delta routine.
;*******************************************************************************
OBJECT_DELTA_LOOKUP:
        DB      $07,$07,$07,$07,$08,$08,$08,$08
        DB      $09,$09,$09,$0A,$0A,$0B,$0B,$0C
        DB      $0C,$0D,$0E,$0F,$10,$11,$12,$13
        DB      $15,$17,$19,$1C,$20,$24,$2A,$33
        DB      $40,$55,$80

;*******************************************************************************
; Compare object positions and set state flags.
;*******************************************************************************

CHECK_OBJECT_INTERACTION:
        LD      HL,$4FDB
        LD      IY,$4EAC
        JR      CHECK_INTERCEPT_RECORD_ACTIVE

LOAD_INTERCEPT_RECORD:
        LD      HL,$4FDC
        LD      IY,$4EBD

CHECK_INTERCEPT_RECORD_ACTIVE:
        LD      A,(IY+$00)
        AND     $C0
        CP      $80
        RET     NZ
        LD      IX,$4E38
        LD      A,(IX+$00)
        AND     $C0
        CP      $80
        RET     NZ
        LD      (HL),$01
        LD      C,$00
        LD      A,(IX+$02)
        CP      (IY+$02)
        JR      NC,STORE_INTERCEPT_FLAGS
        LD      A,(IX+$04)
        SUB     (IY+$04)
        JR      Z,STORE_INTERCEPT_FLAGS
        BIT     7,E
        LD      C,$04
        JR      C,STORE_INTERCEPT_FLAGS
        LD      C,$08

STORE_INTERCEPT_FLAGS:
        LD      A,(IY+$00)
        AND     $F3
        OR      C
        LD      (IY+$00),A
        RST     $10
        CP      $03
        RET     C
        LD      A,(IY+$02)
        CP      $82
        RET     NC
        CP      $10
        RET     C
        CP      (IX+$02)
        RET     C
        LD      A,(IY+$04)
        SUB     (IX+$04)
        ADD     A,$0F
        CP      $1E
        RET     NC
        CALL    $328F
        RET     NZ
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     6,(HL)
        LD      A,(IY+$02)
        SUB     $04
        LD      (IX+$01),A
        LD      A,(IY+$04)
        ADD     A,$03
        LD      (IX+$02),A
        LD      (IX+$00),$8E
        RET

UPDATE_PLAYER_AXIS_VALUE:
        LD      HL,$4F1F
        LD      A,($4E38)
        LD      C,A
        RRA
        RRA
        CALL    CHECK_PLAYER_AXIS_MODE
        LD      A,C
        INC     HL

CHECK_PLAYER_AXIS_MODE:
        AND     $03
        JR      NZ,SELECT_AXIS_ADJUSTMENT
        LD      A,(HL)
        AND     A
        RET     Z
        CP      $01
        RET     Z
        CP      $FF
        RET     Z
        RLA
        LD      A,$01
        JR      C,APPLY_AXIS_ADJUSTMENT
        LD      A,$FF

APPLY_AXIS_ADJUSTMENT:
        JR      ADD_AXIS_ADJUSTMENT

SELECT_AXIS_ADJUSTMENT:
        DEC     A
        LD      A,(HL)
        RLA
        JR      NZ,CHECK_POSITIVE_ADJUSTMENT
        CALL    NC,SET_NEGATIVE_AXIS_ADJUSTMENT

SET_NEGATIVE_AXIS_ADJUSTMENT:
        LD      A,$FF
        JR      ADD_AXIS_ADJUSTMENT

CHECK_POSITIVE_ADJUSTMENT:
        CALL    C,SET_POSITIVE_AXIS_ADJUSTMENT

SET_POSITIVE_AXIS_ADJUSTMENT:
        LD      A,$01

ADD_AXIS_ADJUSTMENT:
        ADD     A,(HL)
        CP      $21
        JR      C,STORE_PLAYER_AXIS_VALUE
        CP      $E0
        RET     C

STORE_PLAYER_AXIS_VALUE:
        LD      (HL),A
        RET

;*******************************************************************************
; Draw three display patterns and prepare numeric display.
;*******************************************************************************

DRAW_PLAYER_DISPLAY:
        LD      HL,$4042
        LD      DE,$3CF8
        CALL    $36D8
        LD      HL,$4046
        LD      DE,$3D04
        CALL    $36D8
        LD      HL,$400C
        LD      DE,$3CE8
        CALL    $36D8
        CALL    $3146
        LD      E,$20
        LD      BC,$8204

DISPLAY_NUMBER_DI:
        DI
        RST     $38
        DB      $36
        RET

DISPLAY_PLAYER_STATE_NUMBER:
        RST     $10
        LD      BC,$C208
        LD      DE,$0280
        LD      IX,$020D
        CALL    DISPLAY_NUMBER_DI
        RST     $18
        SYSSUK  INDEXB
        DW      $4F3B
        LD      C,$0C
        JR      DISPLAY_NUMBER_DI
        CALL    $2DBC

DISPLAY_SELECTION_DIGIT:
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

;*******************************************************************************
; Extract high nibble and enter display path.
;*******************************************************************************

READ_SELECTION_NIBBLE:
        CALL    $31EB
        RRA
        RRA
        RRA
        RRA
        LD      E,$60
        LD      C,$0C
        JR      $2DB2

;*******************************************************************************
; Reset player object and initialize state.
;*******************************************************************************

RESET_PLAYER_OBJECT:
        LD      ($4FD8),A
        LD      IY,$4E38
        LD      (IY+$02),$04
        LD      (IY+$04),$0F
        LD      (IY+$05),$02
        XOR     A
        LD      ($4F1F),A
        LD      ($4F20),A
        LD      (IY+$00),A
        LD      A,($4F1E)
        BIT     2,A
        JR      NZ,DRAW_PLAYER_INTERCEPT_PATTERN
        LD      (IY+$00),$A0
        CALL    $31AB

DRAW_PLAYER_INTERCEPT_PATTERN:
        JP      PREPARE_PLAYER_PATTERN

GET_INTERCEPT_SLOT_COORDINATES:
        CALL    GET_ALTERNATE_SLOT_COORDINATES
        JR      CHECK_INTERCEPT_OBJECT_ACTIVE

GET_INTERCEPT_ALTERNATE_PATTERN:
        CALL    $29AD
        JR      CHECK_INTERCEPT_OBJECT_ACTIVE

GET_INTERCEPT_TRACKED_PATTERN:
        CALL    GET_ALTERNATE_PATTERN_COORDINATES

CHECK_INTERCEPT_OBJECT_ACTIVE:
        LD      A,(IX+$00)
        AND     $C0
        CP      $80
        RET     NZ

CHECK_PLAYER_INTERCEPT:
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

SET_PLAYER_INTERCEPT_STATE:
        SET     6,(IY+$00)
        LD      (IY+$05),$08
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     2,(HL)
        LD      HL,$4F24
        SET     0,(HL)
        RET

;*******************************************************************************
; Service player object state and relative position.
;*******************************************************************************

UPDATE_PLAYER_OBJECT_STATE:
        RES     3,(IY+$07)
        LD      A,($4F1E)
        BIT     4,A
        RET     NZ
        LD      A,(IY+$02)
        CP      $91
        JR      NC,$2E26
        LD      IX,$4E9A
        CALL    READ_OBJECT_PATTERN_POINTER
        CALL    CHECK_INTERCEPT_OBJECT_ACTIVE
        LD      IX,$4ECE
        CALL    GET_INTERCEPT_TRACKED_PATTERN
        LD      IX,$4EDF
        CALL    GET_INTERCEPT_TRACKED_PATTERN
        LD      IX,$4EF0
        CALL    GET_INTERCEPT_ALTERNATE_PATTERN
        LD      IX,$4F07
        CALL    GET_INTERCEPT_ALTERNATE_PATTERN
        LD      IX,$4EAC
        CALL    GET_INTERCEPT_SLOT_COORDINATES
        LD      IX,$4EBD
        CALL    GET_INTERCEPT_SLOT_COORDINATES
        BIT     6,(IY+$00)
        RET     Z
        POP     HL
        RET

ADVANCE_PLAYER_INTERCEPT:
        LD      (IY+$06),$08
        DEC     (IY+$05)
        JP      P,PREPARE_PLAYER_PATTERN
        LD      (IY+$00),$00
        SET     7,(IY+$07)
        CALL    $2A02
        CALL    $3146
        DEC     A
        DAA
        LD      (HL),A
        LD      DE,$4FDA
        LD      A,$02
        LD      (DE),A
        CALL    $31EB
        AND     A
        RET     NZ
        LD      A,$04
        LD      (DE),A
        LD      A,($4F1E)
        BIT     5,A
        CALL    Z,$2A1E
        JP      CLEAR_DISPLAY_MODE

CHECK_PLAYER_OBJECT_STATE:
        LD      IY,$4E38
        BIT     7,(IY+$07)
        RET     NZ
        LD      A,(IY+$00)
        AND     $A0
        CP      $80
        RET     NZ
        BIT     6,(IY+$00)
        JR      NZ,ADVANCE_PLAYER_INTERCEPT
        BIT     3,(IY+$07)
        CALL    NZ,UPDATE_PLAYER_OBJECT_STATE
        LD      HL,$0000
        LD      D,H
        LD      E,L
        EXX
        LD      D,(IY+$04)
        LD      E,(IY+$02)
        LD      HL,$4F1E
        BIT     4,(HL)
        JR      Z,CHECK_HORIZONTAL_OFFSET
        LD      A,E
        SUB     $03
        CP      $03
        JR      NC,CALCULATE_SIGNED_OBJECT_DELTA
        LD      A,D
        SUB     $0E
        CP      $03
        JR      NC,CALCULATE_SIGNED_OBJECT_DELTA
        BIT     2,(HL)
        LD      A,$05
        JR      NZ,CALCULATE_PLAYER_MOVEMENT
        LD      A,$99

;*******************************************************************************
; Calculate movement, bounds and select a display pattern.
;*******************************************************************************

CALCULATE_PLAYER_MOVEMENT:
        JP      RESET_PLAYER_OBJECT

CALCULATE_SIGNED_OBJECT_DELTA:
        LD      A,E
        SUB     $04
        PUSH    AF
        JR      NC,CALCULATE_VERTICAL_OFFSET
        NEG

CALCULATE_VERTICAL_OFFSET:
        LD      E,A
        LD      A,D
        SUB     $0F
        PUSH    AF
        JR      NC,COMPARE_OBJECT_OFFSETS
        NEG

COMPARE_OBJECT_OFFSETS:
        LD      H,A
        CP      E
        PUSH    AF
        JR      C,DIVIDE_OBJECT_OFFSET
        LD      H,E
        LD      E,A

DIVIDE_OBJECT_OFFSET:
        LD      A,H
        AND     A
        JR      Z,ASSEMBLE_SCALED_DELTA
        XOR     A
        LD      L,A
        LD      D,A
        CALL    $2578
        XOR     A

DIVIDE_OFFSET_LOOP:
        INC     A
        ADD     HL,DE
        JR      C,DIVIDE_OFFSET_LOOP

ASSEMBLE_SCALED_DELTA:
        LD      L,A
        LD      DE,$0100
        LD      H,E
        POP     AF
        JR      NC,APPLY_DELTA_SIGNS
        EX      DE,HL

APPLY_DELTA_SIGNS:
        POP     AF
        CALL    NC,$2578
        POP     AF
        CALL    NC,$3036
        JR      RESTORE_MAIN_REGISTERS

CHECK_HORIZONTAL_OFFSET:
        LD      A,E
        CP      $08
        JR      C,APPLY_PLAYER_X_AXIS
        SUB     $2D
        JR      NC,SELECT_HORIZONTAL_OFFSET
        NEG

SELECT_HORIZONTAL_OFFSET:
        CP      E
        JR      NC,SCALE_HORIZONTAL_OFFSET
        LD      A,E

SCALE_HORIZONTAL_OFFSET:
        CALL    SCALE_OBJECT_DELTA
        EXX
        LD      A,$A0
        SUB     (IY+$02)
        LD      C,A
        LD      A,$2D
        SUB     (IY+$04)
        PUSH    AF
        JR      NC,COMPARE_SCALED_OFFSET
        NEG

COMPARE_SCALED_OFFSET:
        LD      B,A
        CP      C
        PUSH    AF
        JR      C,PREPARE_SCALED_DIVISION
        LD      B,C
        LD      C,A

PREPARE_SCALED_DIVISION:
        LD      E,D
        LD      A,B
        SRL     A
        JR      Z,RESTORE_OFFSET_ORDER
        ADD     A,C
        LD      C,$00

DIVIDE_SCALED_OFFSET:
        INC     C
        SUB     B
        JR      C,DIVIDE_SCALED_OFFSET
        LD      B,C
        LD      A,L
        LD      C,$00

DIVIDE_ALTERNATE_OFFSET:
        INC     C
        SUB     B
        JR      C,DIVIDE_ALTERNATE_OFFSET
        LD      E,C

RESTORE_OFFSET_ORDER:
        POP     AF
        JR      C,APPLY_OFFSET_SIGN
        EX      DE,HL

APPLY_OFFSET_SIGN:
        POP     AF
        CALL    C,$2578

RESTORE_MAIN_REGISTERS:
        EXX

APPLY_PLAYER_X_AXIS:
        LD      C,$00
        LD      A,($4F1F)
        CALL    GET_PLAYER_AXIS_DELTA
        EXX
        PUSH    HL
        EXX
        POP     DE
        ADD     HL,DE
        LD      DE,($4E39)
        ADD     HL,DE
        LD      A,H
        CP      $98
        JR      NC,APPLY_PLAYER_Y_AXIS
        CP      (IY+$02)
        JR      Z,STORE_PLAYER_X
        INC     C

STORE_PLAYER_X:
        LD      ($4E39),HL

APPLY_PLAYER_Y_AXIS:
        LD      A,($4F20)
        CALL    GET_PLAYER_AXIS_DELTA
        EXX
        PUSH    DE
        EXX
        POP     DE
        ADD     HL,DE
        LD      DE,($4E3B)
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,CHECK_PLAYER_BOUNDARY
        CP      $54
        JR      NC,CHECK_PLAYER_BOUNDARY
        CP      (IX+$04)
        JR      Z,STORE_PLAYER_Y
        INC     C

STORE_PLAYER_Y:
        LD      ($4E3B),HL

CHECK_PLAYER_BOUNDARY:
        DEC     C
        RET     M
        LD      A,($4F1E)
        BIT     4,A
        JR      NZ,PREPARE_PLAYER_PATTERN
        LD      A,(IY+$00)
        AND     $0F
        JR      Z,PREPARE_PLAYER_PATTERN
        SYSSUK  INDEXB
        DW      $3018
        LD      (IY+$05),A

PREPARE_PLAYER_PATTERN:
        LD      E,(IY+$02)
        LD      D,(IY+$04)
        LD      A,(IY+$05)
        LD      BC,$0007
        LD      HL,$3D5E
        BIT     6,(IY+$00)
        JR      Z,DRAW_PLAYER_PATTERN
        PUSH    AF
        SYSSUK  INDEXB
        DW      $3011
        ADD     A,E
        CP      $8E
        JR      NC,CHECK_PLAYER_DRAW_Y
        LD      E,A

CHECK_PLAYER_DRAW_Y:
        LD      A,(HL)
        ADD     A,D
        CP      $51
        JR      NC,SELECT_ALTERNATE_PLAYER_PATTERN
        LD      D,A

SELECT_ALTERNATE_PLAYER_PATTERN:
        POP     AF
        LD      HL,$3D6E

DRAW_PLAYER_PATTERN:
        PUSH    IY
        POP     IX
        JP      $2781

;*******************************************************************************
; Indexed movement values.
;*******************************************************************************

PLAYER_MOVEMENT_LOOKUP:
        DB      $FD,$FD,$FD,$FD,$FD,$FF,$01,$03
        DB      $00,$04,$00,$06,$07,$05,$00,$02
        DB      $01,$03

GET_PLAYER_AXIS_DELTA:
        LD      HL,$4F1E
        BIT     4,(HL)
        LD      HL,$0000
        RET     NZ
        AND     A
        RET     Z
        JP      P,PREPARE_INDEX_STRIDE_8
        NEG
        CALL    PREPARE_INDEX_STRIDE_8

NEGATE_HL:
        EX      DE,HL
        CALL    NEGATE_DE
        EX      DE,HL
        RET

PREPARE_INDEX_STRIDE_8:
        LD      DE,$0008

ADD_INDEX_STRIDE_8:
        ADD     HL,DE
        DEC     A
        JR      NZ,ADD_INDEX_STRIDE_8
        RET

CHECK_DISPLAY_UPDATE_FLAGS:
        LD      HL,$4F24
        LD      A,(HL)
        AND     $F0
        RET     Z
        RLA
        JR      C,SET_DISPLAY_STATE_BIT5
        RLA
        LD      DE,RAM_SOUND_EVENTS_LOW
        JR      C,CLEAR_DISPLAY_FLAG_HIGH_NIBBLE
        RLA
        JR      C,SET_DISPLAY_STATE_BIT7
        SET     5,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

SET_DISPLAY_OUTPUT_PORTS:
        OUT     (HORCB),A
        LD      A,$20
        OUT     (MAGIC),A
        LD      HL,$0168
        LD      DE,$3D12
        LD      C,$13

PREPARE_COPY_ROW:
        LD      B,$04

COPY_DISPLAY_ROW_BYTE:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    COPY_DISPLAY_ROW_BYTE
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,PREPARE_COPY_ROW
        RET

CLEAR_DISPLAY_FLAG_HIGH_NIBBLE:
        LD      A,(HL)
        AND     $0F
        LD      (HL),A
        EX      DE,HL
        SET     1,(HL)
        CALL    $3E39
        LD      HL,$4FDE
        SET     5,(HL)
        LD      A,$26
        JR      SET_DISPLAY_OUTPUT_PORTS

SET_DISPLAY_STATE_BIT5:
        RES     7,(HL)
        SET     5,(HL)
        LD      DE,$7D5A
        JR      SELECT_DISPLAY_COLUMN_COUNT

SET_DISPLAY_STATE_BIT7:
        RES     5,(HL)
        SET     7,(HL)
        LD      DE,$5A7D

SELECT_DISPLAY_COLUMN_COUNT:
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

PREPARE_DISPLAY_ROW_OFFSET:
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

LIMIT_PLAYER_STATE_VALUE:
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

ADD_PLAYER_INDEX_STRIDE:
        ADD     HL,DE
        DEC     A
        JR      NZ,ADD_PLAYER_INDEX_STRIDE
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

PREPARE_PLAYER_DIGIT_DISPLAY:
        CALL    DISPLAY_NUMBER_WITH_CONTEXT
        INC     HL
        INC     HL
        PUSH    AF
        LD      A,E
        ADD     A,$18
        LD      E,A
        POP     AF
        DEC     A
        JR      NZ,PREPARE_PLAYER_DIGIT_DISPLAY
        RET

;*******************************************************************************
; Write characters using the BIOS CHRDIS register interface.
;*******************************************************************************

DISPLAY_CHARACTER_SEQUENCE:
        LD      B,A
        LD      DE,$0008
        LD      C,$24
        LD      A,$31

DISPLAY_PLAYER_CHARACTER:
        SYSTEM  CHRDIS
        PUSH    AF
        LD      A,E
        ADD     A,$20
        LD      E,A
        POP     AF
        INC     A
        DJNZ    DISPLAY_PLAYER_CHARACTER
        RET

;*******************************************************************************
; Update packed BCD bytes and display the result.
;*******************************************************************************

UPDATE_SCORE:
        CALL    GET_PLAYER_VALUE_ADDRESS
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
        CALL    C,SIGNAL_PLAYER_SCORE_EVENT
        CALL    GET_PLAYER_VALUE_ADDRESS
        ADD     HL,DE
        LD      BC,$C408
        LD      DE,$0148

DISPLAY_NUMBER_WITH_CONTEXT:
        PUSH    IX
        LD      IX,$020D
        DI
        SYSTEM  DISNUM
        POP     IX

;*******************************************************************************
; Read the indexed byte from the player state.
;*******************************************************************************

READ_INDEXED_PLAYER_BYTE:
        RET

GET_PLAYER_VALUE_ADDRESS:
        LD      HL,$4F32

ADD_PLAYER_INDEX:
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
        JR      ADD_PLAYER_INDEX

SIGNAL_PLAYER_SCORE_EVENT:
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     0,(HL)
        LD      B,$05
        JR      ADD_PACKED_PLAYER_VALUE
        LD      B,$01

ADD_PACKED_PLAYER_VALUE:
        CALL    $3146
        LD      A,(HL)
        ADD     A,B
        DAA
        LD      (HL),A
        JP      $2D85

;*******************************************************************************
; Initialize player flags and display state.
;*******************************************************************************

INITIALIZE_PLAYER_STATE:
        LD      IX,$4E38
        RES     5,(IX+$00)
        RES     3,(IX+$07)
        RST     $28
        AND     $F8
        OR      $05
        OUT     (COL1R),A
        CALL    INITIALIZE_VIDEO_ROWS
        CALL    COPY_PLAYER_DISPLAY_PATTERN
        RST     $10
        SUB     $04
        LD      B,$89
        JR      C,STORE_INITIAL_PLAYER_FLAGS
        LD      B,$88
        JR      Z,STORE_INITIAL_PLAYER_FLAGS
        LD      B,$08
        DEC     A
        JR      Z,STORE_INITIAL_PLAYER_FLAGS
        LD      B,$00

STORE_INITIAL_PLAYER_FLAGS:
        LD      A,B
        LD      ($4F1E),A
        LD      A,$08
        LD      ($4F24),A
        RST     $10
        INC     A
        SRL     A
        LD      ($4F23),A
        CALL    LIMIT_PLAYER_STATE_VALUE
        SYSSUK  INDEXB
        DW      $31DB
        LD      ($4FD6),A
        CALL    DISPLAY_PLAYER_STATE_NUMBER
        JP      CLEAR_OBJECT_FLAGS_B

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
        JP      $2DA8

;*******************************************************************************
; Packed decimal player-selection values.
;*******************************************************************************
PLAYER_SELECTION_VALUES:
        DB      $30,$40,$50,$60,$70,$80,$90

;*******************************************************************************
; Generate a bit mask by rotating carry.
;*******************************************************************************

MAKE_BIT_MASK:
        SBC     A,C
        LD      B,A
        XOR     A
        SCF

ROTATE_MASK_LOOP:
        RLA
        DJNZ    ROTATE_MASK_LOOP
        RET

;*******************************************************************************
; Read indexed player flag byte.
;*******************************************************************************

READ_PLAYER_FLAGS:
        RST     $18
        SYSSUK  INDEXB
        DW      $4F25
        RET

;*******************************************************************************
; Initialize paired video rows using alternate registers.
;*******************************************************************************

INITIALIZE_VIDEO_ROWS:
        DI
        LD      A,$04
        OUT     (XPAND),A
        LD      A,$28
        OUT     (MAGIC),A
        LD      HL,$322A
        PUSH    HL
        LD      HL,$072E
        LD      DE,$FFD7
        EXX
        LD      HL,$0756
        LD      DE,$0027
        LD      A,$FF

READ_INLINE_COUNT:
        EX      (SP),HL
        LD      B,(HL)
        INC     HL
        EX      (SP),HL
        EX      AF,AF'
        RST     $28
        RRA
        JR      C,SELECT_ALTERNATE_ACCUMULATOR
        DEC     B

SELECT_ALTERNATE_ACCUMULATOR:
        EX      AF,AF'

STORE_DISPLAY_BYTE_PAIR:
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
        DJNZ    STORE_DISPLAY_BYTE_PAIR
        SRL     A
        JR      NZ,READ_INLINE_COUNT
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
PLAYER_1_TRIGGER:
        LD      E,$01
        JR      CHECK_SELECTED_DIRECTION
PLAYER_2_TRIGGER:
        LD      E,$02
        JR      CHECK_SELECTED_DIRECTION
PLAYER_3_TRIGGER:
        LD      E,$03
        JR      CHECK_SELECTED_DIRECTION
PLAYER_4_TRIGGER:
        LD      E,$04

CHECK_SELECTED_DIRECTION:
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
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     1,(HL)
        LD      A,(IY+$05)
        OR      $80
        LD      C,A
        AND     $07
        SYSSUK  INDEXW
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

SEARCH_FREE_INDEXED_SLOT:
        BIT     7,(IX+$00)
        RET     Z
        ADD     IX,DE
        DJNZ    SEARCH_FREE_INDEXED_SLOT
        RET
        LD      HL,$4E4A
        LD      B,$08

UPDATE_RECORD_GROUP_LOOP:
        CALL    CHECK_RECORD_GROUP_STATE
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    UPDATE_RECORD_GROUP_LOOP
        RET
        LD      HL,$4E4D
        LD      B,$08

UPDATE_SECOND_RECORD_GROUP_LOOP:
        CALL    $3323
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    UPDATE_SECOND_RECORD_GROUP_LOOP
        RET

CHECK_RECORD_GROUP_STATE:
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
        JR      Z,APPLY_RECORD_COORDINATE
        SRA     D
        SRA     E

APPLY_RECORD_COORDINATE:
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
        JR      NZ,SET_RECORD_RENDER_CONTROL
        INC     HL
        INC     HL
        INC     HL

SET_RECORD_RENDER_CONTROL:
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
        IN      A,(INTST)
        CALL    OBJECT_SET_MAGIC_POINTER
        POP     HL
        IN      A,(INTST)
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
        JR      Z,LOAD_COPY_DESCRIPTOR
        ADD     HL,DE

LOAD_COPY_DESCRIPTOR:
        INC     HL
        LD      A,(HL)
        OUT     (MAGIC),A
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

UPDATE_INDEXED_RECORD_LOOP:
        PUSH    BC
        CALL    $3372
        POP     BC
        LD      DE,$000A
        ADD     IY,DE
        DJNZ    UPDATE_INDEXED_RECORD_LOOP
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
        JR      NZ,DEACTIVATE_INDEXED_RECORD
        BIT     5,B
        RET     Z
        LD      A,(IY+$01)
        CP      $98
        JR      C,UPDATE_TRACKED_INTERCEPTS
        LD      HL,$4F1E
        BIT     5,(HL)
        JR      NZ,DEACTIVATE_INDEXED_RECORD
        LD      A,(IY+$02)
        SUB     $2D
        CP      $02
        JR      NC,DEACTIVATE_INDEXED_RECORD
        SET     5,(HL)
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     3,(HL)
        LD      BC,$0050
        RST     $30
        CALL    COPY_PLAYER_DISPLAY_PATTERN
        CALL    LIMIT_PLAYER_STATE_VALUE
        SRL     A
        SUB     $0B
        CPL
        AND     A
        DAA
        LD      ($4FD7),A
        CALL    READ_PLAYER_FLAGS
        AND     A
        CALL    Z,CLEAR_PENDING_DISPLAY_COUNT

DEACTIVATE_INDEXED_RECORD:
        LD      (IY+$00),$00
        SET     7,(IY+$03)

;*******************************************************************************
; Visit object groups and test coordinate overlap.
;*******************************************************************************

UPDATE_OBJECT_GROUPS:
        RET

UPDATE_TRACKED_INTERCEPTS:
        LD      IX,$4E9A
        CALL    GET_TRACKER_PATTERN
        CALL    CHECK_INTERCEPT_ACTIVE
        LD      IX,$4ECE
        CALL    GET_TRACKED_INTERCEPT_PATTERN
        LD      IX,$4EDF
        CALL    GET_TRACKED_INTERCEPT_PATTERN
        LD      IX,$4EF0
        CALL    GET_SECONDARY_INTERCEPT_PATTERN
        LD      IX,$4F07
        CALL    GET_SECONDARY_INTERCEPT_PATTERN
        LD      IX,$4EAC
        CALL    GET_SLOT_INTERCEPT_PATTERN
        LD      IX,$4EBD
        CALL    GET_SLOT_INTERCEPT_PATTERN
        CALL    DEACTIVATE_INDEXED_RECORD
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
        JP      SET_PLAYER_INTERCEPT_STATE

GET_TRACKED_INTERCEPT_PATTERN:
        CALL    GET_TRACKED_PATTERN_COORDINATES
        JR      CHECK_INTERCEPT_ACTIVE

GET_SECONDARY_INTERCEPT_PATTERN:
        CALL    GET_SECONDARY_PATTERN
        JR      CHECK_INTERCEPT_ACTIVE

GET_SLOT_INTERCEPT_PATTERN:
        CALL    GET_SLOT_PATTERN_COORDINATES

CHECK_INTERCEPT_ACTIVE:
        BIT     7,(IX+$00)
        RET     Z
        JR      $344A
        LD      IY,$4E4A
        EXX
        LD      B,$08
        LD      DE,$000A

TEST_INTERCEPT_RECORD_LOOP:
        EXX
        CALL    $3445
        EXX
        ADD     IY,DE
        DJNZ    TEST_INTERCEPT_RECORD_LOOP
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

SET_DISPLAY_MODE_10:
        LD      A,$10
        JR      STORE_DISPLAY_MODE_FLAGS

CLEAR_DISPLAY_MODE:
        XOR     A

STORE_DISPLAY_MODE_FLAGS:
        LD      ($4F24),A
        LD      HL,$4F1E
        SET     4,(HL)
        SET     6,(HL)

;*******************************************************************************
; Update flags and calculate packed decimal bonus display values.
;*******************************************************************************

CALCULATE_BONUS_DISPLAY:
        RST     $38
        DB      PAWS+1,$02
        DI      
        RST     $38
        DB      RECTAN+1,$98,$00,$08,$5B,$00
        LD      A,$F4
        OUT     (COL1R),A
        RST     $18
        CALL    $31E4
        CPL     
        LD      HL,$4F25
        AND     (HL)
        LD      (HL),A
        RST     $18
        RST     $38
        DB      INDEXB+1,$3B,$4F
        LD      ($4F23),A
        DEC     (HL)
        LD      DE,$0000
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        JR      NZ,$34AD
        INC     HL
        PUSH    HL
        CALL    $3154
        LD      HL,$4F1E
        SET     2,(HL)
        RST     $10
        CP      $09
        CALL    NC,$3154
        RST     $10
        LD      D,A
        POP     HL
        SET     5,(HL)
        RST     $10
        EX      DE,HL
        LD      B,A
        XOR     A
        LD      D,A
        ADD     A,$25
        DAA     
        JR      NC,$34BA
        INC     D
        DJNZ    $34B4
        LD      L,A
        LD      A,D
        ADD     A,H
        DAA     
        LD      H,A
        LD      ($4FD3),HL
        LD      B,H
        LD      C,L
        RST     $30

SELECT_BONUS_DISPLAY_TEXT:
        DI
        LD      A,($4F1E)
        BIT     2,A
        LD      HL,$2B1B
        JR      Z,DRAW_BONUS_DISPLAY_TEXT
        LD      HL,$3557

DRAW_BONUS_DISPLAY_TEXT:
        LD      DE,$0C20
        LD      C,$64
        RST     $38
        DB      $34
        LD      HL,$4F23
        LD      DE,$0C88
        LD      BC,$016C
        JR      Z,DRAW_BONUS_NUMBER
        RST     $10
        CP      $0A
        JR      C,DRAW_BONUS_NUMBER
        LD      DE,$0C80
        LD      BC,$826C

DRAW_BONUS_NUMBER:
        RST     $38
        DB      $36
        RST     $38
        DB      STRDIS+1,$24,$1C,$24
        DW      $3539
        RST     $38
        DB      STRDIS+1,$24,$2C,$68
        DW      $3544

;*******************************************************************************
; Display bonus values and extra ship message.
;*******************************************************************************

DISPLAY_BONUS_AND_EXTRA_SHIP:
        RST     $38
        DB      DISNUM+1,$24,$3C,$68,$84,$D3,$4F
        LD      A,($4F1E)
        BIT     2,A
        JR      Z,$3530
        RST     $38
        DB      STRDIS+1,$1C,$52,$2C,$4A,$35
        RST     $10
        CP      $09
        RET     C
        LD      E,$7C
        LD      A,$53
        SYSTEM  CHRDIS
        LD      A,$31
        CALL    $352B
        LD      A,$32
        LD      C,$28
        LD      E,$1C
        SYSTEM  CHRDIS
        RET     
        LD      A,($4E38)
        AND     $80
        JP      NZ,$2ADE
        RET     

TEXT_SURRENDERS:
        DB      "SURRENDERS",0

TEXT_BONUS:
        DB      "BONUS",0

TEXT_EXTRA_SHIP:
        DB      "1 EXTRA SHIP",0

TEXT_SYSTEM:
        DB      "SYSTEM",0

;*******************************************************************************
; Initialize moving-record coordinates and flags.
;*******************************************************************************

INITIALIZE_MOVING_RECORDS:
        LD      IX,$4DC0
        LD      B,$10

INITIALIZE_MOVING_RECORD_LOOP:
        PUSH    BC
        CALL    INITIALIZE_FREE_MOVING_RECORD
        CALL    UPDATE_MOVING_RECORD
        POP     BC
        LD      DE,$0015
        ADD     IX,DE
        DJNZ    INITIALIZE_MOVING_RECORD_LOOP
        RET

INITIALIZE_FREE_MOVING_RECORD:
        BIT     7,(IX+$00)
        RET     NZ
        RST     $28
        AND     $7F
        LD      (IX+$04),A
        SUB     $50
        PUSH    AF
        JR      NC,RANDOMIZE_MOVING_RECORD_DELTA
        NEG

RANDOMIZE_MOVING_RECORD_DELTA:
        LD      E,A
        RST     $28
        AND     $3F
        ADD     A,$08
        LD      (IX+$08),A
        SUB     $28
        PUSH    AF
        JR      NC,COMPARE_MOVING_RECORD_DELTAS
        NEG

COMPARE_MOVING_RECORD_DELTAS:
        CP      E
        JR      C,SCALE_MOVING_RECORD_DELTA
        LD      D,E
        CALL    $35CA
        LD      D,A
        LD      HL,$0100
        JR      STORE_MOVING_RECORD_VELOCITY

SCALE_MOVING_RECORD_DELTA:
        LD      D,A
        LD      A,E
        CALL    $35CA
        LD      L,E
        LD      H,A
        LD      DE,$0100

STORE_MOVING_RECORD_VELOCITY:
        POP     AF
        CALL    C,NEGATE_HL
        LD      (IX+$05),L
        LD      (IX+$06),H
        POP     AF
        CALL    C,NEGATE_DE
        LD      (IX+$01),E
        LD      (IX+$02),D

ACTIVATE_MOVING_RECORD:
        RST     $08
        JR      Z,ACTIVATE_MOVING_RECORD
        OR      $80
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Shift/add arithmetic using the original register and stack sequence.
;*******************************************************************************

SIGNED_SCALE_HELPER:
        NEG
        LD      C,A
        LD      B,$FF
        LD      E,$00
        LD      H,E
        LD      L,E
        LD      A,$10

SCALE_SHIFT_ADD_LOOP:
        EX      DE,HL
        ADD     HL,HL
        EX      DE,HL
        ADC     HL,HL
        PUSH    HL
        ADD     HL,BC
        JR      NC,ADVANCE_SCALE_LOOP
        EX      (SP),HL
        INC     DE

ADVANCE_SCALE_LOOP:
        POP     HL
        DEC     A
        JR      NZ,SCALE_SHIFT_ADD_LOOP
        SRL     E
        SRL     E
        SRL     E
        SRL     E
        RET

UPDATE_MOVING_RECORD:
        BIT     7,(IX+$00)
        RET     Z
        BIT     7,(IX+$0A)
        RET     NZ
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        BIT     7,H
        LD      DE,$0080
        CALL    NZ,NEGATE_DE
        ADD     HL,DE
        LD      (IX+$01),L
        LD      (IX+$02),H
        LD      E,(IX+$03)
        LD      D,(IX+$04)
        ADD     HL,DE
        LD      A,H
        CP      $10
        JR      C,DEACTIVATE_MOVING_RECORD
        CP      $90
        JR      NC,DEACTIVATE_MOVING_RECORD
        CP      (IX+$04)
        JR      Z,STORE_MOVING_RECORD_Y
        INC     C

STORE_MOVING_RECORD_Y:
        LD      (IX+$03),L
        LD      (IX+$04),H
        LD      L,(IX+$05)
        LD      H,(IX+$06)
        BIT     7,H
        LD      DE,$0040
        CALL    NZ,NEGATE_DE
        ADD     HL,DE
        LD      (IX+$05),L
        LD      (IX+$06),H
        LD      E,(IX+$07)
        LD      D,(IX+$08)
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,DEACTIVATE_MOVING_RECORD
        CP      $48
        JR      NC,DEACTIVATE_MOVING_RECORD
        CP      (IX+$08)
        JR      Z,STORE_MOVING_RECORD_SECOND_Y
        INC     C

STORE_MOVING_RECORD_SECOND_Y:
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

DEACTIVATE_MOVING_RECORD:
        LD      (IX+$00),$00
        SET     7,(IX+$0A)
        RET

; Three pattern descriptor pointers.
MOVING_RECORD_DESCRIPTOR_TABLE:
        DW      $368E,$3691,$3694

MOVING_RECORD_DESCRIPTOR_BYTES:
        DB      $01,$01,$40
        DB      $01,$01,$80
        DB      $01,$01,$C0

;*******************************************************************************
; Decrement a nonzero record counter.
;*******************************************************************************

DECREMENT_RECORD_COUNT:
        LD      A,(HL)
        AND     A
        JP      Z,ADVANCE_RECORD_POINTER
        DEC     (HL)
        RET

ADVANCE_RECORD_POINTER:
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
        IN      A,(INTST)
        CALL    $36C2
        POP     HL
        IN      A,(INTST)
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
        JR      Z,ADVANCE_COPY_DESCRIPTOR
        ADD     HL,DE

ADVANCE_COPY_DESCRIPTOR:
        INC     HL
        LD      A,(HL)
        OUT     (MAGIC),A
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

COPY_PATTERN_ROW_LOOP:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

COPY_PATTERN_BYTE_LOOP:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    COPY_PATTERN_BYTE_LOOP
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    COPY_PATTERN_ROW_LOOP
        RET

;*******************************************************************************
; Evaluate relative object coordinates and update its display state.
;*******************************************************************************

UPDATE_RELATIVE_OBJECT:
        LD      IX,$4EF0
        CALL    CHECK_RELATIVE_OBJECT_ACTIVE
        LD      IX,$4F07

CHECK_RELATIVE_OBJECT_ACTIVE:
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
        JR      NC,CHECK_RELATIVE_X_DISTANCE
        ADD     A,C
        JR      C,CHECK_RELATIVE_X_DISTANCE
        SET     0,E
        NEG

CHECK_RELATIVE_X_DISTANCE:
        LD      D,A
        CP      $22
        JR      NC,MEASURE_RELATIVE_Y_DISTANCE
        SET     2,E

MEASURE_RELATIVE_Y_DISTANCE:
        LD      A,(IX+$04)
        SUB     (IY+$04)
        JR      NC,CHECK_RELATIVE_Y_DISTANCE
        ADD     A,C
        JR      C,CHECK_RELATIVE_Y_DISTANCE
        SET     1,E
        NEG

CHECK_RELATIVE_Y_DISTANCE:
        CP      $22
        JR      NC,PREPARE_RELATIVE_RENDER_FLAGS
        SET     3,E

PREPARE_RELATIVE_RENDER_FLAGS:
        LD      B,$80
        EX      AF,AF'
        LD      A,E
        AND     $0C
        CP      $0C
        JR      NZ,SELECT_RELATIVE_RENDER_AXIS
        SET     5,B

SELECT_RELATIVE_RENDER_AXIS:
        EX      AF,AF'
        SRL     C
        CP      D
        JR      C,ADJUST_RELATIVE_X
        SET     4,B
        LD      A,(IX+$04)
        BIT     1,E
        JR      Z,ADJUST_NEGATIVE_RELATIVE_Y
        ADD     A,C
        ADD     A,C
        ADD     A,$0A
        CP      $53
        JR      C,CHECK_RELATIVE_DRAW_Y
        RES     5,B

CHECK_RELATIVE_DRAW_Y:
        CP      $4B
        RET     NC
        JR      STORE_RELATIVE_Y

ADJUST_NEGATIVE_RELATIVE_Y:
        SUB     $12
        RET     C
        BIT     5,B
        JR      Z,CHECK_RELATIVE_Y_MINIMUM
        SUB     $08
        RET     C

CHECK_RELATIVE_Y_MINIMUM:
        CP      $08
        JR      NC,STORE_RELATIVE_Y
        RES     5,B
        ADD     A,$08

STORE_RELATIVE_Y:
        LD      D,A
        LD      A,(IX+$02)
        ADD     A,C
        BIT     3,E
        LD      E,A
        JR      STORE_RELATIVE_PATTERN_COORDINATES

ADJUST_RELATIVE_X:
        LD      A,(IX+$02)
        BIT     0,E
        JR      Z,ADJUST_NEGATIVE_RELATIVE_X
        ADD     A,C
        ADD     A,C
        ADD     A,$0A
        JR      CHECK_RELATIVE_DRAW_X

ADJUST_NEGATIVE_RELATIVE_X:
        SUB     $12
        BIT     5,B
        JR      Z,CHECK_RELATIVE_DRAW_X
        SUB     $08

CHECK_RELATIVE_DRAW_X:
        CP      $88
        RET     NC
        LD      E,A
        LD      A,(IX+$04)
        ADD     A,C
        LD      D,A

STORE_RELATIVE_PATTERN_COORDINATES:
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
        JP      Z,CHECK_PATTERN_RENDER_FLAGS
        INC     (HL)

CHECK_PATTERN_RENDER_FLAGS:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,SELECT_PATTERN_RENDER_MODE
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,(INTST)
        PUSH    HL
        CALL    SELECT_PATTERN_RENDER_MODE
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

;*******************************************************************************
; Select the pattern descriptor and transfer to the row-copy path.
;*******************************************************************************

SELECT_PATTERN_RENDER_MODE:
        BIT     4,(HL)
        JR      Z,SELECT_RENDER_MODE_DATA
        LD      DE,$3825
        BIT     5,(HL)
        LD      A,$08
        JR      Z,SET_ALTERNATE_ROW_COUNT
        LD      A,$10

SET_ALTERNATE_ROW_COUNT:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      LOAD_RENDER_DESCRIPTOR

SELECT_RENDER_MODE_DATA:
        LD      DE,$381D
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,SET_TWO_ROW_COUNT
        LD      C,$24
        LD      A,$04

SET_TWO_ROW_COUNT:
        EXX
        LD      B,$02
        EXX

LOAD_RENDER_DESCRIPTOR:
        EX      AF,AF'
        INC     HL
        LD      A,(HL)
        OUT     (MAGIC),A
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
UNIDENTIFIED_RENDER_TRAILER:
        DB      $51,$53          ; Original bytes at $3835-$3836; use not established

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
        DB      $FF              ; Byte preceding graphics records

;*******************************************************************************
; PATTERN_3A07
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A07:
        DB      $03,$04     ; Width, height
        DB      $00,$3F,$20 ; . . . . . 3 3 3 . 2 . .
        DB      $97,$D5,$83 ; 2 1 1 3 3 1 1 1 2 . . 3
        DB      $9F,$55,$88 ; 2 1 3 3 1 1 1 1 2 . 2 .
        DB      $00,$3F,$0C ; . . . . . 3 3 3 . . 3 .

;*******************************************************************************
; PATTERN_3A15
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A15:
        DB      $03,$04     ; Width, height
        DB      $00,$2A,$08 ; . . . . . 2 2 2 . . 2 .
        DB      $97,$F5,$8C ; 2 1 1 3 3 3 1 1 2 . 3 .
        DB      $97,$D5,$81 ; 2 1 1 3 3 1 1 1 2 . . 1
        DB      $00,$2A,$30 ; . . . . . 2 2 2 . 3 . .

;*******************************************************************************
; PATTERN_3A23
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A23:
        DB      $03,$04     ; Width, height
        DB      $00,$15,$03 ; . . . . . 1 1 1 . . . 3
        DB      $95,$FD,$A0 ; 2 1 1 1 3 3 3 1 2 2 . .
        DB      $95,$7D,$B0 ; 2 1 1 1 1 3 3 1 2 3 . .
        DB      $00,$15,$02 ; . . . . . 1 1 1 . . . 2

;*******************************************************************************
; PATTERN_3A31
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A31:
        DB      $02,$04 ; Width, height
        DB      $30,$FC ; . 3 . . 3 3 3 .
        DB      $8F,$57 ; 2 . 3 3 1 1 1 3
        DB      $13,$EB ; . 1 . 3 3 2 2 3
        DB      $2C,$FC ; . 2 3 . 3 3 3 .

;*******************************************************************************
; PATTERN_3A3B
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A3B:
        DB      $02,$04 ; Width, height
        DB      $83,$C0 ; 2 . . 3 3 . . .
        DB      $3D,$30 ; . 3 3 1 . 3 . .
        DB      $04,$B0 ; . . 1 . 2 3 . .
        DB      $E3,$C0 ; 3 2 . 3 3 . . .

;*******************************************************************************
; PATTERN_3A45
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A45:
        DB      $01,$04 ; Width, height
        DB      $C8     ; 3 . 2 .
        DB      $30     ; . 3 . .
        DB      $1B     ; . 1 2 3
        DB      $0C     ; . . 3 .

;*******************************************************************************
; PATTERN_3A4B
; 1 bytes/row = 4 pixels wide, 3 rows
;*******************************************************************************
PATTERN_3A4B:
        DB      $01,$03 ; Width, height
        DB      $80     ; 2 . . .
        DB      $00     ; . . . .
        DB      $C0     ; 3 . . .

;*******************************************************************************
; PATTERN_3A50
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A50:
        DB      $02,$07 ; Width, height
        DB      $00,$FC ; . . . . 3 3 3 .
        DB      $03,$68 ; . . . 3 1 2 2 .
        DB      $0D,$BC ; . . 3 1 2 3 3 .
        DB      $56,$C0 ; 1 1 1 2 3 . . .
        DB      $0D,$BC ; . . 3 1 2 3 3 .
        DB      $03,$68 ; . . . 3 1 2 2 .
        DB      $00,$FC ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_3A60
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A60:
        DB      $02,$07 ; Width, height
        DB      $FC,$00 ; 3 3 3 . . . . .
        DB      $A7,$00 ; 2 2 1 3 . . . .
        DB      $F9,$C0 ; 3 3 2 1 3 . . .
        DB      $0E,$54 ; . . 3 2 1 1 1 .
        DB      $F9,$C0 ; 3 3 2 1 3 . . .
        DB      $A7,$00 ; 2 2 1 3 . . . .
        DB      $FC,$00 ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_3A70
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A70:
        DB      $02,$07 ; Width, height
        DB      $EC,$EC ; 3 2 3 . 3 2 3 .
        DB      $EC,$EC ; 3 2 3 . 3 2 3 .
        DB      $DB,$9C ; 3 1 2 3 2 1 3 .
        DB      $36,$70 ; . 3 1 2 1 3 . .
        DB      $0D,$C0 ; . . 3 1 3 . . .
        DB      $01,$00 ; . . . 1 . . . .
        DB      $01,$00 ; . . . 1 . . . .

;*******************************************************************************
; PATTERN_3A80
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A80:
        DB      $02,$07 ; Width, height
        DB      $40,$00 ; 1 . . . . . . .
        DB      $13,$F0 ; . 1 . 3 3 3 . .
        DB      $09,$6C ; . . 2 1 1 2 3 .
        DB      $34,$F8 ; . 3 1 . 3 3 2 .
        DB      $37,$30 ; . 3 1 3 . 3 . .
        DB      $3B,$C0 ; . 3 2 3 3 . . .
        DB      $0E,$00 ; . . 3 2 . . . .

;*******************************************************************************
; PATTERN_3A90
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3A90:
        DB      $02,$07 ; Width, height
        DB      $00,$04 ; . . . . . . 1 .
        DB      $3F,$10 ; . 3 3 3 . 1 . .
        DB      $E5,$80 ; 3 2 1 1 2 . . .
        DB      $BC,$70 ; 2 3 3 . 1 3 . .
        DB      $33,$70 ; . 3 . 3 1 3 . .
        DB      $0F,$B0 ; . . 3 3 2 3 . .
        DB      $02,$C0 ; . . . 2 3 . . .

;*******************************************************************************
; PATTERN_3AA0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3AA0:
        DB      $02,$07 ; Width, height
        DB      $0E,$00 ; . . 3 2 . . . .
        DB      $3B,$C0 ; . 3 2 3 3 . . .
        DB      $37,$30 ; . 3 1 3 . 3 . .
        DB      $34,$F8 ; . 3 1 . 3 3 2 .
        DB      $09,$6C ; . . 2 1 1 2 3 .
        DB      $13,$F0 ; . 1 . 3 3 3 . .
        DB      $40,$00 ; 1 . . . . . . .

;*******************************************************************************
; PATTERN_3AB0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3AB0:
        DB      $02,$07 ; Width, height
        DB      $02,$C0 ; . . . 2 3 . . .
        DB      $0F,$B0 ; . . 3 3 2 3 . .
        DB      $33,$70 ; . 3 . 3 1 3 . .
        DB      $BC,$70 ; 2 3 3 . 1 3 . .
        DB      $E5,$80 ; 3 2 1 1 2 . . .
        DB      $3F,$10 ; . 3 3 3 . 1 . .
        DB      $00,$04 ; . . . . . . 1 .

;*******************************************************************************
; PATTERN_3AC0
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3AC0:
        DB      $01,$04 ; Width, height
        DB      $0B     ; . . 2 3
        DB      $07     ; . . 1 3
        DB      $07     ; . . 1 3
        DB      $0B     ; . . 2 3

;*******************************************************************************
; PATTERN_3AC6
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3AC6:
        DB      $01,$04 ; Width, height
        DB      $0E     ; . . 3 2
        DB      $06     ; . . 1 2
        DB      $06     ; . . 1 2
        DB      $0E     ; . . 3 2

;*******************************************************************************
; PATTERN_3ACC
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3ACC:
        DB      $02,$04 ; Width, height
        DB      $F0,$A0 ; 3 3 . . 2 2 . .
        DB      $C5,$20 ; 3 . 1 1 . 2 . .
        DB      $C5,$20 ; 3 . 1 1 . 2 . .
        DB      $F0,$A0 ; 3 3 . . 2 2 . .

;*******************************************************************************
; PATTERN_3AD6
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AD6:
        DB      $02,$06 ; Width, height
        DB      $A8,$3F ; 2 2 2 . . 3 3 3
        DB      $A8,$3F ; 2 2 2 . . 3 3 3
        DB      $A1,$4F ; 2 2 . 1 1 . 3 3
        DB      $A1,$4F ; 2 2 . 1 1 . 3 3
        DB      $A8,$3F ; 2 2 2 . . 3 3 3
        DB      $A8,$3F ; 2 2 2 . . 3 3 3

;*******************************************************************************
; PATTERN_3AE4
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AE4:
        DB      $02,$06 ; Width, height
        DB      $FC,$2A ; 3 3 3 . . 2 2 2
        DB      $FC,$2A ; 3 3 3 . . 2 2 2
        DB      $F1,$4A ; 3 3 . 1 1 . 2 2
        DB      $F1,$4A ; 3 3 . 1 1 . 2 2
        DB      $FC,$2A ; 3 3 3 . . 2 2 2
        DB      $FC,$2A ; 3 3 3 . . 2 2 2

;*******************************************************************************
; PATTERN_3AF2
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AF2:
        DB      $02,$06 ; Width, height
        DB      $02,$C0 ; . . . 2 3 . . .
        DB      $02,$C0 ; . . . 2 3 . . .
        DB      $01,$C0 ; . . . 1 3 . . .
        DB      $01,$C0 ; . . . 1 3 . . .
        DB      $02,$C0 ; . . . 2 3 . . .
        DB      $02,$C0 ; . . . 2 3 . . .

;*******************************************************************************
; PATTERN_3B00
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3B00:
        DB      $02,$06 ; Width, height
        DB      $03,$80 ; . . . 3 2 . . .
        DB      $03,$80 ; . . . 3 2 . . .
        DB      $01,$80 ; . . . 1 2 . . .
        DB      $01,$80 ; . . . 1 2 . . .
        DB      $03,$80 ; . . . 3 2 . . .
        DB      $03,$80 ; . . . 3 2 . . .

;*******************************************************************************
; PATTERN_3B0E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B0E:
        DB      $01,$04 ; Width, height
        DB      $AF     ; 2 2 3 3
        DB      $97     ; 2 1 1 3
        DB      $97     ; 2 1 1 3
        DB      $AF     ; 2 2 3 3

;*******************************************************************************
; PATTERN_3B14
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B14:
        DB      $01,$04 ; Width, height
        DB      $FA     ; 3 3 2 2
        DB      $D6     ; 3 1 1 2
        DB      $D6     ; 3 1 1 2
        DB      $FA     ; 3 3 2 2

;*******************************************************************************
; PATTERN_3B1A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B1A:
        DB      $01,$04 ; Width, height
        DB      $2C     ; . 2 3 .
        DB      $1C     ; . 1 3 .
        DB      $1C     ; . 1 3 .
        DB      $2C     ; . 2 3 .

;*******************************************************************************
; PATTERN_3B20
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B20:
        DB      $01,$04 ; Width, height
        DB      $38     ; . 3 2 .
        DB      $18     ; . 1 2 .
        DB      $18     ; . 1 2 .
        DB      $38     ; . 3 2 .

;*******************************************************************************
; PATTERN_3B26
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B26:
        DB      $01,$02 ; Width, height
        DB      $B0     ; 2 3 . .
        DB      $70     ; 1 3 . .

;*******************************************************************************
; PATTERN_3B2A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B2A:
        DB      $01,$02 ; Width, height
        DB      $60     ; 1 2 . .
        DB      $F0     ; 3 3 . .

;*******************************************************************************
; PATTERN_3B2E
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B2E:
        DB      $01,$02 ; Width, height
        DB      $D0     ; 3 1 . .
        DB      $E0     ; 3 2 . .

;*******************************************************************************
; PATTERN_3B32
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3B32:
        DB      $01,$02 ; Width, height
        DB      $F0     ; 3 3 . .
        DB      $90     ; 2 1 . .

;*******************************************************************************
; PATTERN_3B36
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3B36:
        DB      $02,$08 ; Width, height
        DB      $2A,$A8 ; . 2 2 2 2 2 2 .
        DB      $20,$08 ; . 2 . . . . 2 .
        DB      $C8,$10 ; 3 . 2 . . 1 . .
        DB      $10,$81 ; . 1 . . 2 . . 1
        DB      $02,$08 ; . . . 2 . . 2 .
        DB      $C4,$30 ; 3 . 1 . . 3 . .
        DB      $30,$0C ; . 3 . . . . 3 .
        DB      $3F,$FC ; . 3 3 3 3 3 3 .

;*******************************************************************************
; PATTERN_3B48
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3B48:
        DB      $02,$06 ; Width, height
        DB      $20,$28 ; . 2 . . . 2 2 .
        DB      $C9,$18 ; 3 . 2 1 . 1 2 .
        DB      $00,$01 ; . . . . . . . 1
        DB      $92,$03 ; 2 1 . 2 . . . 3
        DB      $34,$F0 ; . 3 1 . 3 3 . .
        DB      $3F,$0C ; . 3 3 3 . . 3 .

;*******************************************************************************
; PATTERN_3B56
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3B56:
        DB      $01,$04 ; Width, height
        DB      $88     ; 2 . 2 .
        DB      $10     ; . 1 . .
        DB      $43     ; 1 . . 3
        DB      $3C     ; . 3 3 .

;*******************************************************************************
; PATTERN_3B5C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B5C:
        DB      $03,$0A     ; Width, height
        DB      $00,$DC,$00 ; . . . . 3 1 3 . . . . .
        DB      $03,$CF,$00 ; . . . 3 3 . 3 3 . . . .
        DB      $0F,$F3,$C0 ; . . 3 3 3 3 . 3 3 . . .
        DB      $3E,$1D,$00 ; . 3 3 2 . 1 3 1 . . . .
        DB      $FE,$FC,$00 ; 3 3 3 2 3 3 3 . . . . .
        DB      $FB,$D0,$00 ; 3 3 2 3 3 1 . . . . . .
        DB      $FA,$FC,$00 ; 3 3 2 2 3 3 3 . . . . .
        DB      $3E,$91,$00 ; . 3 3 2 2 1 . 1 . . . .
        DB      $0F,$EC,$00 ; . . 3 3 3 2 3 . . . . .
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B7C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B7C:
        DB      $03,$0A     ; Width, height
        DB      $00,$00,$00 ; . . . . . . . . . . . .
        DB      $03,$00,$00 ; . . . 3 . . . . . . . .
        DB      $0F,$03,$C0 ; . . 3 3 . . . 3 3 . . .
        DB      $3C,$CD,$F0 ; . 3 3 . 3 . 3 1 3 3 . .
        DB      $E1,$DF,$30 ; 3 2 . 1 3 1 3 3 . 3 . .
        DB      $EB,$3C,$B0 ; 3 2 2 3 . 3 3 . 2 3 . .
        DB      $FA,$A6,$C0 ; 3 3 2 2 2 2 1 2 3 . . .
        DB      $3E,$BF,$00 ; . 3 3 2 2 3 3 3 . . . .
        DB      $0F,$F0,$00 ; . . 3 3 3 3 . . . . . .
        DB      $03,$00,$00 ; . . . 3 . . . . . . . .

;*******************************************************************************
; PATTERN_3B9C
; 3 bytes/row = 12 pixels wide, 9 rows
;*******************************************************************************
PATTERN_3B9C:
        DB      $03,$09     ; Width, height
        DB      $00,$00,$00 ; . . . . . . . . . . . .
        DB      $00,$DC,$00 ; . . . . 3 1 3 . . . . .
        DB      $03,$CF,$C0 ; . . . 3 3 . 3 3 3 . . .
        DB      $00,$76,$70 ; . . . . 1 3 1 2 1 3 . .
        DB      $00,$5E,$F0 ; . . . . 1 1 3 2 3 3 . .
        DB      $03,$3A,$B0 ; . . . 3 . 3 2 2 2 3 . .
        DB      $36,$6B,$C0 ; . 3 1 2 1 2 2 3 3 . . .
        DB      $08,$FB,$00 ; . . 2 . 3 3 2 3 . . . .
        DB      $02,$FC,$00 ; . . . 2 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_3BB9
; 3 bytes/row = 12 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BB9:
        DB      $03,$08     ; Width, height
        DB      $00,$00,$00 ; . . . . . . . . . . . .
        DB      $03,$BC,$00 ; . . . 3 2 3 3 . . . . .
        DB      $0E,$AB,$00 ; . . 3 2 2 2 2 3 . . . .
        DB      $3D,$BA,$C0 ; . 3 3 1 2 3 2 2 3 . . .
        DB      $37,$CE,$C0 ; . 3 1 3 3 . 3 2 3 . . .
        DB      $F1,$74,$80 ; 3 3 . 1 1 3 1 . 2 . . .
        DB      $3C,$0F,$C0 ; . 3 3 . . . 3 3 3 . . .
        DB      $00,$03,$00 ; . . . . . . . 3 . . . .

;*******************************************************************************
; PATTERN_3BD3
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD3:
        DB      $01,$04 ; Width, height
        DB      $F4     ; 3 3 1 .
        DB      $B8     ; 2 3 2 .
        DB      $1F     ; . 1 3 3
        DB      $2C     ; . 2 3 .

;*******************************************************************************
; PATTERN_3BD9
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD9:
        DB      $01,$04 ; Width, height
        DB      $0C     ; . . 3 .
        DB      $53     ; 1 1 . 3
        DB      $BE     ; 2 3 3 2
        DB      $20     ; . 2 . .

;*******************************************************************************
; PATTERN_3BDF
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BDF:
        DB      $01,$04 ; Width, height
        DB      $38     ; . 3 2 .
        DB      $F7     ; 3 3 1 3
        DB      $1C     ; . 1 3 .
        DB      $3B     ; . 3 2 3

;*******************************************************************************
; PATTERN_3BE5
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BE5:
        DB      $01,$04 ; Width, height
        DB      $0C     ; . . 3 .
        DB      $B6     ; 2 3 1 2
        DB      $1C     ; . 1 3 .
        DB      $BC     ; 2 3 3 .

;*******************************************************************************
; PATTERN_3BEB
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3BEB:
        DB      $02,$05 ; Width, height
        DB      $12,$00 ; . 1 . 2 . . . .
        DB      $3B,$40 ; . 3 2 3 1 . . .
        DB      $EE,$00 ; 3 2 3 2 . . . .
        DB      $1B,$40 ; . 1 2 3 1 . . .
        DB      $04,$00 ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3BF7
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3BF7:
        DB      $02,$07 ; Width, height
        DB      $24,$80 ; . 2 1 . 2 . . .
        DB      $06,$C4 ; . . 1 2 3 . 1 .
        DB      $47,$20 ; 1 . 1 3 . 2 . .
        DB      $20,$38 ; . 2 . . . 3 2 .
        DB      $CC,$E0 ; 3 . 3 . 3 2 . .
        DB      $19,$84 ; . 1 2 1 2 . 1 .
        DB      $04,$C0 ; . . 1 . 3 . . .

;*******************************************************************************
; PATTERN_3C07
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3C07:
        DB      $03,$0A     ; Width, height
        DB      $02,$20,$00 ; . . . 2 . 2 . . . . . .
        DB      $0C,$CC,$80 ; . . 3 . 3 . 3 . 2 . . .
        DB      $21,$03,$00 ; . 2 . 1 . . . 3 . . . .
        DB      $04,$00,$90 ; . . 1 . . . . . 2 1 . .
        DB      $80,$00,$40 ; 2 . . . . . . . 1 . . .
        DB      $20,$00,$30 ; . 2 . . . . . . . 3 . .
        DB      $70,$00,$20 ; 1 3 . . . . . . . 2 . .
        DB      $10,$00,$80 ; . 1 . . . . . . 2 . . .
        DB      $38,$E4,$40 ; . 3 2 . 3 2 1 . 1 . . .
        DB      $02,$32,$00 ; . . . 2 . 3 . 2 . . . .

;*******************************************************************************
; PATTERN_3C27
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C27:
        DB      $01,$04 ; Width, height
        DB      $0C     ; . . 3 .
        DB      $11     ; . 1 . 1
        DB      $6C     ; 1 2 3 .
        DB      $07     ; . . 1 3

;*******************************************************************************
; PATTERN_3C2D
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C2D:
        DB      $01,$04 ; Width, height
        DB      $00     ; . . . .
        DB      $00     ; . . . .
        DB      $0B     ; . . 2 3
        DB      $06     ; . . 1 2

;*******************************************************************************
; PATTERN_3C33
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C33:
        DB      $02,$05 ; Width, height
        DB      $01,$00 ; . . . 1 . . . .
        DB      $E0,$C0 ; 3 2 . . 3 . . .
        DB      $40,$40 ; 1 . . . 1 . . .
        DB      $C2,$C0 ; 3 . . 2 3 . . .
        DB      $04,$00 ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3C3F
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C3F:
        DB      $02,$04 ; Width, height
        DB      $04,$00 ; . . 1 . . . . .
        DB      $03,$00 ; . . . 3 . . . .
        DB      $08,$40 ; . . 2 . 1 . . .
        DB      $30,$00 ; . 3 . . . . . .

;*******************************************************************************
; PATTERN_3C49
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C49:
        DB      $01,$04 ; Width, height
        DB      $00     ; . . . .
        DB      $08     ; . . 2 .
        DB      $11     ; . 1 . 1
        DB      $0C     ; . . 3 .

;*******************************************************************************
; PATTERN_3C4F
; 1 bytes/row = 4 pixels wide, 3 rows
;*******************************************************************************
PATTERN_3C4F:
        DB      $01,$03 ; Width, height
        DB      $00     ; . . . .
        DB      $03     ; . . . 3
        DB      $04     ; . . 1 .

;*******************************************************************************
; PATTERN_3C54
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C54:
        DB      $02,$06 ; Width, height
        DB      $00,$30 ; . . . . . 3 . .
        DB      $03,$70 ; . . . 3 1 3 . .
        DB      $28,$40 ; . 2 2 . 1 . . .
        DB      $AD,$F0 ; 2 2 3 1 3 3 . .
        DB      $0B,$40 ; . . 2 3 1 . . .
        DB      $00,$70 ; . . . . 1 3 . .

;*******************************************************************************
; PATTERN_3C62
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C62:
        DB      $02,$06 ; Width, height
        DB      $08,$00 ; . . 2 . . . . .
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $2E,$00 ; . 2 3 2 . . . .
        DB      $34,$C0 ; . 3 1 . 3 . . .
        DB      $5D,$40 ; 1 1 3 1 1 . . .
        DB      $CC,$F0 ; 3 . 3 . 3 3 . .

;*******************************************************************************
; PATTERN_3C70
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C70:
        DB      $02,$06 ; Width, height
        DB      $D0,$00 ; 3 1 . . . . . .
        DB      $1E,$00 ; . 1 3 2 . . . .
        DB      $F7,$A0 ; 3 3 1 3 2 2 . .
        DB      $12,$80 ; . 1 . 2 2 . . .
        DB      $DC,$00 ; 3 1 3 . . . . .
        DB      $C0,$00 ; 3 . . . . . . .

;*******************************************************************************
; PATTERN_3C7E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C7E:
        DB      $02,$06 ; Width, height
        DB      $F3,$30 ; 3 3 . 3 . 3 . .
        DB      $17,$50 ; . 1 1 3 1 1 . .
        DB      $31,$C0 ; . 3 . 1 3 . . .
        DB      $0B,$80 ; . . 2 3 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $02,$00 ; . . . 2 . . . .

;*******************************************************************************
; PATTERN_3C8C
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C8C:
        DB      $02,$08 ; Width, height
        DB      $03,$B0 ; . . . 3 2 3 . .
        DB      $3F,$DC ; . 3 3 3 3 1 3 .
        DB      $EC,$BC ; 3 2 3 . 2 3 3 .
        DB      $F0,$33 ; 3 3 . . . 3 . 3
        DB      $E8,$07 ; 3 2 2 . . . 1 3
        DB      $F9,$DF ; 3 3 2 1 3 1 3 3
        DB      $3E,$7C ; . 3 3 2 1 3 3 .
        DB      $0F,$C0 ; . . 3 3 3 . . .

;*******************************************************************************
; PATTERN_3C9E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C9E:
        DB      $02,$08 ; Width, height
        DB      $00,$F0 ; . . . . 3 3 . .
        DB      $0D,$CC ; . . 3 1 3 . 3 .
        DB      $3C,$DF ; . 3 3 . 3 1 3 3
        DB      $E8,$07 ; 3 2 2 . . . 1 3
        DB      $EC,$1B ; 3 2 3 . . 1 2 3
        DB      $EA,$EC ; 3 2 2 2 3 2 3 .
        DB      $3B,$F0 ; . 3 2 3 3 3 . .
        DB      $0C,$00 ; . . 3 . . . . .

;*******************************************************************************
; PATTERN_3CB0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CB0:
        DB      $02,$07 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $03,$F0 ; . . . 3 3 3 . .
        DB      $3D,$F8 ; . 3 3 1 3 3 2 .
        DB      $C4,$33 ; 3 . 1 . . 3 . 3
        DB      $EC,$0A ; 3 2 3 . . . 2 2
        DB      $3A,$2C ; . 3 2 2 . 2 3 .
        DB      $0B,$F0 ; . . 2 3 3 3 . .

;*******************************************************************************
; PATTERN_3CC0
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CC0:
        DB      $02,$07 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $0A,$B0 ; . . 2 2 2 3 . .
        DB      $3D,$28 ; . 3 3 1 . 2 2 .
        DB      $34,$08 ; . 3 1 . . . 2 .
        DB      $F0,$2C ; 3 3 . . . 2 3 .
        DB      $37,$F0 ; . 3 1 3 3 3 . .
        DB      $0F,$40 ; . . 3 3 1 . . .

;*******************************************************************************
; PATTERN_3CD0
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CD0:
        DB      $02,$05 ; Width, height
        DB      $36,$00 ; . 3 1 2 . . . .
        DB      $A2,$C0 ; 2 2 . 2 3 . . .
        DB      $4C,$40 ; 1 . 3 . 1 . . .
        DB      $E2,$80 ; 3 2 . 2 2 . . .
        DB      $27,$00 ; . 2 1 3 . . . .

;*******************************************************************************
; PATTERN_3CDC
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CDC:
        DB      $02,$05 ; Width, height
        DB      $2D,$00 ; . 2 3 1 . . . .
        DB      $44,$80 ; 1 . 1 . 2 . . .
        DB      $D5,$C0 ; 3 1 1 1 3 . . .
        DB      $84,$40 ; 2 . 1 . 1 . . .
        DB      $1E,$00 ; . 1 3 2 . . . .

;*******************************************************************************
; PATTERN_3CE8
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3CE8:
        DB      $02,$07 ; Width, height
        DB      $01,$00 ; . . . 1 . . . .
        DB      $01,$00 ; . . . 1 . . . .
        DB      $0D,$C0 ; . . 3 1 3 . . .
        DB      $36,$70 ; . 3 1 2 1 3 . .
        DB      $DB,$9C ; 3 1 2 3 2 1 3 .
        DB      $EC,$EC ; 3 2 3 . 3 2 3 .
        DB      $EC,$EC ; 3 2 3 . 3 2 3 .

;*******************************************************************************
; PATTERN_3CF8
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3CF8:
        DB      $02,$05 ; Width, height
        DB      $1B,$00 ; . 1 2 3 . . . .
        DB      $CC,$40 ; 3 . 3 . 1 . . .
        DB      $B7,$80 ; 2 3 1 3 2 . . .
        DB      $4C,$C0 ; 1 . 3 . 3 . . .
        DB      $39,$00 ; . 3 2 1 . . . .

;*******************************************************************************
; PATTERN_3D04
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3D04:
        DB      $02,$04 ; Width, height
        DB      $A0,$F0 ; 2 2 . . 3 3 . .
        DB      $85,$30 ; 2 . 1 1 . 3 . .
        DB      $85,$30 ; 2 . 1 1 . 3 . .
        DB      $A0,$F0 ; 2 2 . . 3 3 . .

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
