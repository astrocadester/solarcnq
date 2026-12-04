;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE 28 CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3702
; Original   : solarcnqp28.bin — SHA-1 90900ec2c1fb9d476db22fd479400a6315230f9f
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
SND_MODULATOR_1                   EQU $09
SND_MODULATOR_2                   EQU $0A
SND_AUX_COUNTDOWN                 EQU $0B
SND_YIELD                         EQU $0C
SND_END                           EQU $0D
SND_JUMP                          EQU $0E

        ORG     $2000

;*******************************************************************************
; Cartridge startup metadata and restart vectors
;*******************************************************************************

CART_HEADER:
        DB      $55,$18,$02,$86,$20,$1C,$20

RST08_VECTOR:
        JP      RST08_RANDOM_2BIT
RST10_VECTOR:
        JP      $2E60
RST18_VECTOR:
        JP      $2E60
RST20_VECTOR:
        JP      $2E60
RST28_VECTOR:
        JP      $2E60
RST30_VECTOR:
        JP      $2E60

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:

;*******************************************************************************
; Zero byte preceding the interrupt vector.
;*******************************************************************************

HEADER_PREFIX:
        DB      $00

;*******************************************************************************
; Interrupt vector address.
;*******************************************************************************

IRQ_VECTOR_WORD:
        DW      $2090

;*******************************************************************************
; Clear parameter RAM, obtain menu input and initialize player settings.
;*******************************************************************************

CONFIGURE_GAME_PARAMETERS:
        RST     $38
        DB      FILL+1,$00,$4F,$B0,$00,$00
        RST     $38
        DB      MENU+1,$86,$20,$74,$20
        LD      A,$80
        JR      $202F
        LD      A,$40
        LD      ($4F36),A
        RST     $38
        DB      GETPAR+1,$67,$20
        LD      BC,$4FF3
        LD      A,($4FF3)
        LD      B,A
        DEC     A
        CP      $04
        JR      NC,$2032
        LD      HL,$4F26
        LD      (HL),$07
        INC     HL
        DJNZ    $2045

;*******************************************************************************
; Interrupt initialization and game entry
;*******************************************************************************

INIT_INTERRUPTS:
        DI
        LD      A,$1A
        OUT     (INFBK),A
        LD      A,$20
        LD      I,A
        JP      NATIVE_21DD

TEXT_EASY:
        DB      "EASY",0

TEXT_MEDIUM:
        DB      "MEDIUM",0

TEXT_HARD:
        DB      "HARD",0

TEXT_NUMBER_OF_PLAYERS:
        DB      "# OF PLAYERS",0

;*******************************************************************************
; Original menu pointer words.
;*******************************************************************************

MENU_POINTER_TABLE:
        DW      $207A
        DW      $2056
        DW      $2029
        DW      $2080
        DW      $205B
        DW      $2032
        DW      $0000
        DW      $2062
        DW      $202D

TEXT_GAME_TITLE:
        DB      "CONQUERER",0

;*******************************************************************************
; Interrupt context save and restore
;*******************************************************************************

IRQ_SAVE_CONTEXT:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL
        PUSH    IX
        PUSH    IY
        EX      AF,AF'
        PUSH    AF
        EXX
        PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    NATIVE_20B1
        POP     HL
        POP     DE
        POP     BC
        EXX
        POP     AF
        EX      AF,AF'
        POP     IY
        POP     IX
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RET

NATIVE_20B1:
        LD      A,($4F1F)
        OR      $00
        OUT     (HORCB),A
        LD      A,($4F36)
        RRA
        JP      NC,NATIVE_2139
        LD      A,($4FEB)
        AND     $07
        CALL    Z,NATIVE_2185
        CALL    NATIVE_21A0
        CALL    NATIVE_2194
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_2106
        LD      HL,$4DC9
        CALL    NATIVE_338B
        LD      HL,$4DF3
        CALL    NATIVE_338B
        LD      HL,$4E1D
        CALL    NATIVE_338B
        LD      HL,$4E47
        CALL    NATIVE_338B
        LD      HL,$4E71
        CALL    NATIVE_338B
        LD      HL,$4E9B
        CALL    NATIVE_338B
        LD      HL,$4EC5
        CALL    NATIVE_338B
        LD      HL,$4EEF
        CALL    NATIVE_338B
        JP      NATIVE_2172

NATIVE_2106:
        LD      HL,$4DDE
        CALL    NATIVE_338B
        LD      HL,$4E08
        CALL    NATIVE_338B
        LD      HL,$4E32
        CALL    NATIVE_338B
        LD      HL,$4E5C
        CALL    NATIVE_338B
        LD      HL,$4E86
        CALL    NATIVE_338B
        LD      HL,$4EB0
        CALL    NATIVE_338B
        LD      HL,$4EDA
        CALL    NATIVE_338B
        LD      HL,$4F04
        CALL    NATIVE_338B
        JP      NATIVE_2172

NATIVE_2139:
        LD      HL,$4E67
        CALL    NATIVE_338B
        CALL    NATIVE_3019
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_215D
        LD      HL,$4EDA
        CALL    NATIVE_338B
        LD      HL,$4EEC
        CALL    NATIVE_338B
        LD      HL,$4F09
        CALL    $3490
        JP      NATIVE_216C

NATIVE_215D:
        CALL    NATIVE_2DE1
        LD      HL,$4EC9
        CALL    NATIVE_338B
        LD      HL,$4EFD
        CALL    NATIVE_338B

NATIVE_216C:
        CALL    NATIVE_300A
        CALL    NATIVE_2B33

NATIVE_2172:
        CALL    $3696
        LD      A,($4F1F)
        OUT     (HORCB),A
        JP      $0200

;*******************************************************************************
; Two four-byte palette records.
;*******************************************************************************

GAME_PALETTES:
        DB      $63,$7D,$F4,$00,$63,$7D,$F4,$00

NATIVE_2185:
        LD      HL,$4F10
        LD      A,(HL)
        OUT     (COL3R),A
        INC     HL
        LD      A,(HL)
        OUT     (COL1R),A
        INC     HL
        LD      A,(HL)
        OUT     (COL0R),A
        RET

NATIVE_2194:
        LD      A,($4F36)
        BIT     1,A
        RET     Z
        LD      A,($4F10)
        OUT     (COL0L),A
        RET

NATIVE_21A0:
        LD      A,($4FEB)
        AND     $07
        RET     NZ
        LD      HL,$4F36
        BIT     1,(HL)
        RET     NZ
        LD      DE,$4F13
        LD      A,(DE)
        CP      $50
        JR      C,NATIVE_21BC
        SET     1,(HL)
        LD      A,$02
        LD      ($4FD5),A
        RET

NATIVE_21BC:
        AND     $03
        LD      C,A
        LD      B,$00
        EX      DE,HL
        LD      A,(HL)
        INC     (HL)
        SRL     A
        SRL     A
        ADD     A,$52
        LD      E,A
        LD      D,$4D
        LD      HL,$21D9
        ADD     HL,BC
        LD      A,(HL)
        EX      DE,HL
        LD      (HL),A
        LD      C,$28
        ADD     HL,BC
        LD      (HL),A
        RET

;*******************************************************************************
; Four video values preceding the game entry.
;*******************************************************************************

VIDEO_VALUES:
        DB      $40,$50,$54,$55

NATIVE_21DD:
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F1F
        LD      (HL),$00
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F31
        LD      (HL),$00
        LD      HL,$4F36
        SET     0,(HL)

;*******************************************************************************
; Original BIOS macro commands and inline operands.
;*******************************************************************************
INITIALIZE_GAME_DISPLAY_UPI:
        SYSTEM  INTPC
        DB      SETOUT+1,$B0,$A4,$C8
        DB      COLSET+1,$B8,$22
        DB      RCALL+1,$E7,$28
        DB      RECTAN+1,$00,$00,$A0,$58,$AA
        DB      RECTAN+1,$10,$03,$80,$40,$00
        DB      RCALL+1,$B8,$26
        DB      STRDIS+1,$3C,$46,$2C,$83,$22
        DB      RECTAN+1,$28,$54,$50,$04,$00
        DB      RECTAN+1,$00,$46,$20,$03,$00
        DB      RECTAN+1,$00,$47,$14,$01,$AA
        DB      RECTAN+1,$00,$4C,$20,$03,$00
        DB      RECTAN+1,$00,$4D,$1E,$01,$55
        DB      RECTAN+1,$00,$52,$20,$03,$00
        DB      RECTAN+1,$00,$53,$0F,$01,$FF
        DB      RECTAN+1,$7F,$48,$04,$02,$FF
        DB      RECTAN+1,$80,$4A,$02,$0C,$55
        DB      RECTAN+1,$85,$4B,$04,$03,$55
        DB      RECTAN+1,$86,$4D,$02,$09,$FF
        DB      RECTAN+1,$8B,$4E,$02,$02,$FF
        DB      RECTAN+1,$8C,$50,$02,$06,$55
        DB      RCALL+1,$92,$26
        DB      COLSET+1,$7D,$21
        DB      XINTC

;*******************************************************************************
; Initialize state and service foreground input.
;*******************************************************************************
SERVICE_FOREGROUND_INPUT:
        LD      A,$A4
        LD      ($4F1F),A
        CALL    $26E7
        EI      
        RST     $38
        DB      SENTRY+1,$B8,$22
        SYSSUK  DOIT
        DW      SECONDARY_DOIT_TABLE
        CALL    $3693
        CALL    $324C
        JR      $226F

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2283:
        DB      "SPEED",0

;*******************************************************************************
; Service gameplay objects, sound and input.
;*******************************************************************************
GAME_FOREGROUND_LOOP:
        LD      HL,$4F36
        RES     0,(HL)
        RES     1,(HL)
        XOR     A
        LD      ($4F1F),A
        RST     $38
        DB      MCALL+1,$95,$28
        EI      
        CALL    $30C0
        RST     $38
        DB      SENTRY+1,$B8,$22
        SYSSUK  DOIT
        DW      GAME_DOIT_TABLE
        CALL    $2BED
        CALL    $3693
        CALL    $2980
        CALL    $22C0
        CALL    $2445
        CALL    $2732
        JR      $2298

;*******************************************************************************
; Eight zero bytes.
;*******************************************************************************
FOREGROUND_PADDING:
        DB      $00,$00,$00,$00,$00,$00,$00,$00

;*******************************************************************************
; Update indexed tracking coordinates and object flags.
;*******************************************************************************
UPDATE_INDEXED_TRACKING_OBJECT:
        CALL    $23B1
        LD      B,A
        BIT     7,B
        RET     Z
        LD      C,(IX+$07)
        BIT     7,C
        RET     NZ
        BIT     6,B
        JP      NZ,$234F
        BIT     5,B
        JP      NZ,$2369
        BIT     3,C
        JP      NZ,$2369
        LD      (IX+$06),$03
        LD      C,$00
        LD      A,B
        AND     $0F
        RST     $38
        DB      INDEXW+1,$C1,$23
        AND     $03
        RST     $38
        DB      INDEXB+1,$D9,$23
        LD      HL,($4EC5)
        ADD     HL,DE
        CP      H
        JR      C,$2360
        LD      A,H
        CP      (IX+$03)
        JR      Z,$22FD
        INC     C
        LD      ($4EC5),HL
        LD      A,B
        AND     $03
        BIT     4,B
        JR      Z,$2309
        OR      $04
        RST     $38
        DB      INDEXW+1,$C9,$23
        AND     $03
        RST     $38
        DB      INDEXB+1,$41,$24
        LD      HL,($4EC7)
        ADD     HL,DE
        CP      H
        JR      C,$2360
        LD      A,H
        CP      $09
        JR      C,$2360
        CP      (IX+$05)
        JR      Z,$2325
        INC     C
        LD      ($4EC7),HL
        DEC     C
        RET     M
        INC     (IX+$01)
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      A,B
        AND     $03
        BIT     6,(IX+$00)
        LD      HL,$38F0
        JR      NZ,$2349
        LD      HL,$38D0
        LD      B,A
        LD      A,(IX+$01)
        AND     $0C
        OR      B
        LD      BC,$0007
        JP      $265A
        RES     3,(IX+$07)
        LD      (IX+$06),$03
        INC     (IX+$00)
        BIT     2,(IX+$00)
        JR      Z,$232D
        LD      (IX+$00),$00
        SET     7,(IX+$07)
        RET     
        LD      A,B
        AND     $03
        LD      B,A
        PUSH    BC
        CALL    $2394
        CALL    $3154
        CALL    $23A6
        CALL    $2DA9
        POP     BC
        LD      A,B
        RST     $38
        DB      INDEXB+1,$E5,$23
        LD      C,A
        INC     B
        XOR     A
        SCF     
        RLA     
        DJNZ    $2384
        OR      (IX+$01)
        LD      (IX+$01),A
        LD      (IX+$00),$C0
        JP      $2E8A
        CALL    $23B1
        AND     $03
        RST     $38
        DB      INDEXW+1,$DD,$23
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET     
        CALL    $23B1
        AND     $03
        RST     $38
        DB      INDEXW+1,$B9,$23
        JR      $239D
        LD      IX,$4EC3
        LD      A,(IX+$00)

;*******************************************************************************
; Indexed coordinate values, masks and zero fields.
;*******************************************************************************
TRACKING_LOOKUP_VALUES:
        DB      $C9,$0E,$05,$10,$07,$12,$09,$14
        DB      $0B,$00,$00,$00,$00,$00,$00,$00
        DB      $00,$00,$01,$80,$00,$40,$00,$20
        DB      $00,$00,$FF,$80,$FF,$C0,$FF,$E0
        DB      $FF,$9C,$9A,$98,$96,$08,$05,$0A
        DB      $07,$0C,$09,$0E,$0B,$04,$03,$02
        DB      $01

NATIVE_23E9:
        SET     0,B
        LD      A,($4F0D)
        BIT     6,A
        JP      NZ,NATIVE_255F
        LD      IX,$4EC3
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     1,(HL)
        RST     $08
        LD      D,A
        LD      A,($4E65)
        CP      $2E
        LD      A,$09
        JR      NC,NATIVE_2415
        LD      A,D
        SYSSUK  INDEXB
        DW      TRACKER_DIRECTION_INDEX
        SET     4,D

NATIVE_2415:
        LD      (IX+$05),A
        RST     $38
        DB      RANGED+1,$8C
        LD      (IX+$03),A
        CALL    $2439
        LD      B,C
        LD      A,($4E63)
        CALL    $2439
        LD      A,C
        CP      B
        LD      A,$80
        JR      Z,NATIVE_2434
        SET     3,A
        JR      C,NATIVE_2434
        XOR     $0C

NATIVE_2434:
        OR      D
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Repeated subtraction by 50.
;*******************************************************************************

DIVIDE_BY_50:
        LD      C,$FF

NATIVE_243B:
        INC     C
        SUB     $32
        JR      NC,NATIVE_243B
        RET
TRACKER_DIRECTION_INDEX:
        DB      $58,$54,$50,$4C

;*******************************************************************************
; Update tracked object coordinates and state.
;*******************************************************************************

UPDATE_TRACKED_OBJECT:
        LD      IX,$4EE6
        LD      C,(IX+$07)
        BIT     7,C
        RET     NZ
        LD      B,(IX+$00)
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_2505
        BIT     5,B
        JP      NZ,NATIVE_2520
        BIT     3,C
        JP      NZ,NATIVE_2520
        LD      C,$00
        LD      IY,$4E60
        EXX     
        LD      A,(IY+$03)
        SUB     (IX+$03)
        JR      NC,NATIVE_2475
        NEG     

NATIVE_2475:
        LD      D,A
        LD      A,(IY+$05)
        SUB     (IX+$05)
        JR      NC,NATIVE_2480
        NEG     

NATIVE_2480:
        LD      H,A
        LD      L,$40
        LD      E,L

NATIVE_2484:
        SRL     H
        JR      Z,NATIVE_2494
        SRL     D
        JR      NZ,NATIVE_2484

NATIVE_248C:
        SRL     L
        SRL     H
        JR      NZ,NATIVE_248C
        JR      NATIVE_249A

NATIVE_2494:
        SRL     E
        SRL     D
        JR      NZ,NATIVE_2494

NATIVE_249A:
        PUSH    HL
        EXX     
        POP     DE
        LD      HL,($4EE8)
        LD      A,(IY+$03)
        SUB     H
        CALL    C,NATIVE_2545
        ADD     A,$04
        CP      $08
        JR      C,NATIVE_24BC
        ADD     HL,DE
        LD      A,H
        CP      $A0
        JR      NC,NATIVE_2517
        CP      (IX+$03)
        JR      Z,NATIVE_24B9
        INC     C

NATIVE_24B9:
        LD      ($4EE8),HL

NATIVE_24BC:
        EXX     
        PUSH    DE
        EXX     
        POP     DE
        LD      HL,($4EEA)
        LD      A,(IY+$05)
        SUB     H
        CALL    C,NATIVE_2545
        ADD     A,$02
        CP      $04
        JR      C,NATIVE_24E3
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,NATIVE_2517
        CP      $57
        JR      NC,NATIVE_2517
        CP      (IX+$05)
        JR      Z,NATIVE_24E0
        INC     C

NATIVE_24E0:
        LD      ($4EEA),HL

NATIVE_24E3:
        DEC     C
        RET     M
        CALL    NATIVE_2A44

NATIVE_24E8:
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      BC,$0007
        BIT     6,(IX+$00)
        LD      HL,$3908
        JR      Z,NATIVE_2502
        LD      HL,$3910

NATIVE_2502:
        JP      $265A

NATIVE_2505:
        RES     3,(IX+$07)
        LD      (IX+$06),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,NATIVE_24E8

NATIVE_2517:
        LD      (IX+$00),$00
        SET     7,(IX+$07)
        RET     

NATIVE_2520:
        DEC     (IX+$01)
        CALL    UPDATE_PLAYER_MOVEMENT
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     4,(HL)
        CALL    NATIVE_2A52
        CALL    NATIVE_254D
        CALL    NATIVE_3154
        LD      DE,$0910
        CALL    NATIVE_2550
        CALL    NATIVE_2DA9
        LD      BC,$0006
        CALL    $2E8A
        JR      NATIVE_24E8

NATIVE_2545:
        LD      A,D
        CPL     
        LD      D,A
        LD      A,E
        CPL     
        LD      E,A
        INC     DE
        RET     

NATIVE_254D:
        LD      DE,$0709

NATIVE_2550:
        LD      IX,$4EE6
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET     
EVENT_CLEAR_B:
        LD      B,$00

NATIVE_255F:
        LD      A,($4F0D)
        BIT     6,A
        RET     NZ
        LD      A,B
        CP      $0F
        RET     Z
        LD      A,($4EC3)
        LD      HL,$4EE6
        OR      (HL)
        LD      HL,$4EF8
        OR      (HL)
        LD      HL,$4ED5
        OR      (HL)
        RLA
        JR      C,NATIVE_2592
        LD      A,($4EE7)
        LD      HL,$4EF9
        OR      (HL)
        JR      NZ,NATIVE_2592
        LD      HL,$4F0D
        BIT     5,(HL)
        JR      Z,NATIVE_2592
        SET     4,(HL)
        SET     6,(HL)
        JP      NATIVE_3184

NATIVE_2592:
        LD      A,$01
        LD      ($4FD6),A
        LD      A,($4E60)
        AND     $B0
        CP      $80
        RET     NZ

;*******************************************************************************
; Select a native address using BIOS INDEXW.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        RST     $08
        SYSSUK  INDEXW
        DW      OBJECT_DISPATCH_TABLE
        EX      DE,HL
        JP      (HL)

;*******************************************************************************
; Four indexed native destinations.
;*******************************************************************************

OBJECT_DISPATCH_TABLE:
        DW      $26F9
        DW      $25AE
        DW      $2957
        DW      $23E9

NATIVE_25AE:
        SET     1,B
        LD      IX,$4EE6
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,(IX+$01)
        AND     A
        JP      Z,NATIVE_255F
        LD      A,($4F11)
        SYSSUK  INDEXW
        DW      $25E2
        RST     $38
        DB      RANGED+1,$00
        AND     E
        ADD     A,D
        CALL    NATIVE_2728
        LD      (IX+$05),A
        LD      (IX+$03),$93
        LD      (IX+$00),$80
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     3,(HL)
        RET

;*******************************************************************************
; Indexed direction masks.
;*******************************************************************************

DIRECTION_MASKS:
        DB      $0F,$25,$0F,$24,$1F,$13,$3F,$0C

;*******************************************************************************
; BIOS event dispatch records.
;*******************************************************************************

; Event byte: bits 5-0 = SENTRY event, $40 = native call, $80 = macro call.
; No high bits = native jump. ENDx ($C0) terminates the table.
GAME_DOIT_TABLE:
        DB      $54             ; Player 1 trigger changed
        DW      PLAYER_1_TRIGGER
        DB      $55             ; Player 1 joystick changed
        DW      PLAYER_1_JOYSTICK
        DB      $56             ; Player 2 trigger changed
        DW      PLAYER_2_TRIGGER
        DB      $57             ; Player 2 joystick changed
        DW      PLAYER_2_JOYSTICK
        DB      $58             ; Player 3 trigger changed
        DW      PLAYER_3_TRIGGER
        DB      $59             ; Player 3 joystick changed
        DW      PLAYER_3_JOYSTICK
        DB      $5A             ; Player 4 trigger changed
        DW      PLAYER_4_TRIGGER
        DB      $5B             ; Player 4 joystick changed
        DW      PLAYER_4_JOYSTICK
        DB      $4F             ; Semaphore 6 changed
        DW      UPDATE_RANDOMIZED_PLAYER_STATE
        DB      $50             ; Semaphore 7 changed
        DW      DISPLAY_SCORE_VALUE
        DB      $51             ; Seconds timer expired
        DW      SERVICE_ALL_COUNTERS
        DB      $41             ; Counter 0 expired
        DW      SET_PENDING_GAME_FLAG
        DB      $06             ; Counter 5 expired (jump)
        DW      GAME_FOREGROUND_LOOP
        DB      $42             ; Counter 1 expired
        DW      EVENT_CLEAR_B
        DB      $43             ; Counter 2 expired
        DW      NATIVE_2AC1
        DB      $0E             ; Semaphore 5 changed (jump)
        DW      NATIVE_21DD
        DB      $04             ; Counter 3 expired (jump)
        DW      NATIVE_21DD
        DB      ENDx

;*******************************************************************************
; Decrement all BIOS counters.
;*******************************************************************************

SERVICE_ALL_COUNTERS:
        RST     $38
        DB      DECCTS+1,$FF
        JP      $33EE

;*******************************************************************************
; Select direction and update player object flags.
;*******************************************************************************

SELECT_PLAYER_DIRECTION:
PLAYER_1_JOYSTICK:
        LD      E,$01
        JR      $2632
PLAYER_2_JOYSTICK:
        LD      E,$02
        JR      $2632
PLAYER_3_JOYSTICK:
        LD      E,$03
        JR      $2632
PLAYER_4_JOYSTICK:
        LD      E,$04
        LD      A,($4F25)
        CP      E
        RET     NZ
        LD      HL,$4E60
        BIT     5,(HL)
        INC     HL
        JR      Z,$2643
        LD      A,B
        AND     $08
        LD      B,A
        LD      A,(HL)
        AND     $F0
        OR      B
        LD      (HL),A
        RET     

;*******************************************************************************
; Set pending game-state bit.
;*******************************************************************************

SET_PENDING_GAME_FLAG:
        LD      HL,$4F12
        SET     1,(HL)
        RET     

;*******************************************************************************
; Two event/destination records and terminator.
;*******************************************************************************
SECONDARY_DOIT_TABLE:
        DB      $01             ; Counter 0 expired (jump)
        DW      GAME_FOREGROUND_LOOP
        DB      $51             ; Seconds timer expired
        DW      SERVICE_SELECTED_COUNTERS
        DB      ENDx

;*******************************************************************************
; Decrement selected BIOS counters.
;*******************************************************************************

SERVICE_SELECTED_COUNTERS:
        RST     $38
        DB      DECCTS+1,$0F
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
        JR      NZ,NATIVE_2669
        LD      C,$05
        ADD     HL,BC

NATIVE_2669:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    NATIVE_2683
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
        RET

NATIVE_2683:
        LD      A,E
        AND     $03
        OR      $20
        INC     HL
        LD      (HL),A
        CALL    NATIVE_2E45
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        RET

;*******************************************************************************
; Initialize screen rows and randomized values.
;*******************************************************************************

INITIALIZE_DISPLAY_ROWS:
        LD      HL,$4AC4
        LD      C,$04

NATIVE_2697:
        LD      B,$03
        PUSH    HL

NATIVE_269A:
        EX      DE,HL

NATIVE_269B:
        RST     $08
        JR      Z,NATIVE_269B
        SYSSUK  INDEXB
        DW      $26F5
        EX      DE,HL
        LD      DE,$0028
        LD      (HL),A
        ADD     HL,DE
        LD      (HL),A
        ADD     HL,DE
        LD      (HL),A
        ADD     HL,DE
        LD      (HL),A
        LD      E,$C8
        ADD     HL,DE
        DJNZ    NATIVE_269A
        POP     HL
        INC     HL
        DEC     C
        JR      NZ,NATIVE_2697
        RET     
        LD      HL,$4054
        LD      C,$08

NATIVE_26BD:
        LD      B,$10

NATIVE_26BF:
        PUSH    HL
        EXX     
        POP     HL
        RST     $38
        DB      RANGED+1,$00
        AND     $07
        INC     A
        LD      B,A
        LD      DE,$0028

NATIVE_26CC:
        ADD     HL,DE
        DJNZ    NATIVE_26CC
        RST     $08
        INC     A
        LD      B,A

NATIVE_26D2:
        RST     $08
        JR      Z,NATIVE_26D2

NATIVE_26D5:
        RLCA    
        RLCA    
        DJNZ    NATIVE_26D5
        LD      (HL),A
        EXX     
        INC     HL
        INC     HL
        DJNZ    NATIVE_26BF
        LD      DE,$0120
        ADD     HL,DE
        DEC     C
        JR      NZ,NATIVE_26BD
        RET     
        LD      HL,$4F10
        LD      B,$03

NATIVE_26EC:
        RST     $38
        DB      RANGED+1,$00
        AND     $FB
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_26EC
        RET     
UNIDENTIFIED_DISPLAY_VALUES:
        DB      $A0,$A5,$AF      ; Original bytes at $26F6-$26F8; use not established

NATIVE_26F9:
        SET     2,B
        LD      IX,$4EF8
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,(IX+$01)
        AND     A
        JP      Z,NATIVE_255F
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     4,(HL)
        RST     $38
        DB      RANGED+1,$00
        AND     $3F
        ADD     A,$0C
        CALL    NATIVE_2728
        LD      (IX+$04),A
        LD      (IX+$03),$93
        LD      (IX+$00),$80
        RET

NATIVE_2728:
        LD      B,A
        SUB     $27
        CP      $0A
        LD      A,B
        RET     NC
        ADD     A,$0B
        RET

;*******************************************************************************
; Update object position, direction and state.
;*******************************************************************************

UPDATE_PRIMARY_TRACKED_OBJECT:
        CALL    NATIVE_2853
        LD      B,A
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_27EB
        BIT     5,B
        JP      NZ,NATIVE_2806
        BIT     3,C
        JP      NZ,NATIVE_2806
        AND     $0C
        LD      D,A
        LD      A,(IX+$04)
        CP      $2E
        JR      C,NATIVE_275C
        SUB     $5C
        NEG     

NATIVE_275C:
        SUB     $12
        LD      E,$77
        JR      C,NATIVE_2770
        SUB     $06
        LD      E,$57
        JR      C,NATIVE_2770
        SUB     $06
        LD      E,$37
        JR      C,NATIVE_2770
        LD      E,$17

NATIVE_2770:
        LD      A,(IX+$03)
        CP      E
        JR      NC,NATIVE_2778
        SET     4,B

NATIVE_2778:
        BIT     4,B
        JR      NZ,NATIVE_2790
        LD      D,$0C
        CP      $38
        JR      C,NATIVE_2790
        LD      D,$08
        CP      $58
        JR      C,NATIVE_2790
        LD      D,$04
        CP      $78
        JR      C,NATIVE_2790
        LD      D,$00

NATIVE_2790:
        LD      A,B
        AND     $F3
        OR      D
        LD      (IX+$00),A
        LD      A,B
        AND     $0C
        CP      D
        JR      Z,NATIVE_27A0
        DEC     (IX+$04)

NATIVE_27A0:
        LD      A,D
        RRA     
        RRA     
        SYSSUK  INDEXB
        DW      $286B
        BIT     4,B
        JR      Z,NATIVE_27AD
        NEG     

NATIVE_27AD:
        LD      E,A
        RLA     
        LD      D,$00
        JR      NC,NATIVE_27B4
        DEC     D

NATIVE_27B4:
        LD      HL,($4EFA)
        ADD     HL,DE
        LD      A,H
        BIT     4,B
        LD      D,$94
        JR      Z,NATIVE_27C1
        LD      D,$90

NATIVE_27C1:
        CP      D
        JR      NC,NATIVE_27FD
        CP      (IX+$03)
        LD      ($4EFA),HL
        RET     Z
        CALL    NATIVE_2A44

NATIVE_27CE:
        LD      A,(IX+$00)
        AND     $0F
        LD      E,(IX+$03)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3918
        JR      Z,NATIVE_27E8
        LD      HL,$3938

NATIVE_27E8:
        JP      $265A

NATIVE_27EB:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,NATIVE_27CE

NATIVE_27FD:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET     

NATIVE_2806:
        DEC     (IX+$01)
        JR      NZ,NATIVE_2813
        LD      HL,$4F0D
        SET     1,(HL)
        CALL    NATIVE_2874

NATIVE_2813:
        CALL    NATIVE_2B97
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     4,(HL)
        CALL    NATIVE_2A52
        CALL    NATIVE_2832
        CALL    NATIVE_3154
        CALL    NATIVE_2846
        CALL    NATIVE_2DA9
        LD      BC,$0007
        CALL    $2E8A
        JR      NATIVE_27CE

NATIVE_2832:
        CALL    NATIVE_2853
        RRA     
        RRA     
        AND     $03
        SYSSUK  INDEXW
        DW      $2863

NATIVE_283D:
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$04)
        RET     

NATIVE_2846:
        CALL    NATIVE_2853
        RRA     
        RRA     
        AND     $03
        SYSSUK  INDEXW
        DW      $285B
        JR      NATIVE_283D

NATIVE_2853:
        LD      IX,$4EF8
        LD      A,(IX+$00)
        RET     

;*******************************************************************************
; Four indexed direction words followed by coordinate values and masks.
;*******************************************************************************
TRACKING_DIRECTION_VALUES_P28:
        DB      $0D,$09,$0F,$09,$11,$09,$13,$09
        DB      $06,$03,$08,$05,$0A,$07,$0C,$09
        DB      $F8,$F0,$E8,$E0

NATIVE_286F:
        LD      HL,$287B
        JR      NATIVE_2877

NATIVE_2874:
        LD      HL,$2880

NATIVE_2877:
        DI      
        JP      $33C4

;*******************************************************************************
; Two native pattern-copy descriptor records.
;*******************************************************************************
PLAYER_DISPLAY_COPY_RECORDS:
        DB      $20              ; Magic control
        DW      $06DE,PATTERN_2885
PLAYER_DISPLAY_COPY_RECORD_2:
        DB      $20              ; Magic control
        DW      $06DE,PATTERN_288D

;*******************************************************************************
; Two one-byte-wide, six-row pattern records.
;*******************************************************************************
PLAYER_DISPLAY_PATTERN_DATA:
PATTERN_2885:
        DB      $01,$06 ; Width, height
        DB      $3F     ; . 3 3 3
        DB      $3F     ; . 3 3 3
        DB      $FF     ; 3 3 3 3
        DB      $FF     ; 3 3 3 3
        DB      $3F     ; . 3 3 3
        DB      $3F     ; . 3 3 3
PATTERN_288D:
        DB      $01,$06 ; Width, height
        DB      $22     ; . 2 . 2
        DB      $22     ; . 2 . 2
        DB      $88     ; 2 . 2 .
        DB      $88     ; 2 . 2 .
        DB      $22     ; . 2 . 2
        DB      $11     ; . 1 . 1

PLAYER_DISPLAY_MACRO:
        DB      COLSET+1
        DW      $217D
        DB      RCALL+1
        DW      $28E7
        DB      SETOUT+1
        DB      $B8,$00,$C8
        DB      RCALL+1
        DW      $28F2
        DB      STRDIS+1
        DB      $23,$00,$4C
        DW      $294D
        DB      RCALL+1
        DW      $2916
        DB      STRDIS+1
        DB      $0A,$36,$54
        DW      $2940
        DB      RCALL+1
        DW      $2E60
        DB      SETB+1
        DB      $01
        DW      RAM_SOUND_EVENTS_HIGH
        DB      RCALL+1
        DW      $2923
        DB      RCALL+1
        DW      $28E7
        DB      STRDIS+1
        DB      $1E,$0C,$D4
        DW      $294A
        DB      RCALL+1
        DW      $2E60
        DB      SETB+1
        DB      $01
        DW      RAM_SOUND_EVENTS_MIDDLE
        DB      RCALL+1
        DW      $2927
        DB      RCALL+1
        DW      $28E7
        DB      SETB+1
        DB      $80
        DW      $4FDE
        DB      DISNUM+1
        DB      $40,$00,$04,$01
        DW      $4F25
        DB      RCALL+1
        DW      $2B6C
        DB      SETB+1
        DB      $08
        DW      $4F12
        DB      RCALL+1
        DW      $2BAF
        DB      MRET
        DI

;*******************************************************************************
; Clear display and update player status.
;*******************************************************************************
PLAYER_DISPLAY_HELPERS:
        RST     $38
        DB      FILL+1,$00,$40,$20,$0F,$00
        JP      $3690
        LD      HL,$4F36
        BIT     5,(HL)
        RES     5,(HL)
        RET     NZ
        LD      B,$04
        LD      A,($4FF3)
        INC     A
        LD      C,A
        LD      HL,$4F25
        LD      A,(HL)
        INC     A
        CP      C
        JR      C,$290B
        LD      A,$01
        LD      (HL),A
        CALL    $2EB2
        LD      A,(HL)
        AND     A
        RET     NZ
        DJNZ    $28FC
        SYSTEM  QUIT
        LD      C,$48
        LD      DE,$1948
        LD      A,($4F25)
        OR      $30
        SYSTEM  CHRDIS
        RET     
        LD      D,$60
        JR      $2929
        LD      D,$34
        RST     $38
        DB      PAWS+1,$02
        PUSH    DE
        CALL    $3693
        POP     DE
        LD      A,($4F25)
        ADD     A,$0F
        LD      C,A
        IN      A,(C)
        BIT     4,A
        RET     NZ
        DEC     D
        JR      NZ,$2929
        RET     

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2940:
        DB      "GET READY",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_294A:
        DB      "GO",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_294D:
        DB      "PLAYER",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2954:
        DB      "UP",0

NATIVE_2957:
        SET     3,B
        LD      IX,$4ED5
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,($4F0D)
        BIT     5,A
        JP      NZ,NATIVE_255F
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     2,(HL)
        LD      (IX+$04),$2E
        LD      (IX+$02),$8C
        LD      (IX+$00),$80
        JP      NATIVE_2AC1

;*******************************************************************************
; Update secondary object coordinates and state.
;*******************************************************************************
UPDATE_SECONDARY_TRACKED_OBJECT:
        LD      IX,$4ED5
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        LD      B,(IX+$00)
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,$2A07
        BIT     5,B
        JP      NZ,$2A22
        BIT     3,C
        JP      NZ,$2A22
        LD      C,$00
        LD      HL,($4ED6)
        LD      A,H
        CALL    $2A6E
        ADD     HL,DE
        LD      DE,$FF40
        ADD     HL,DE
        LD      A,H
        CP      $A0
        JR      NC,$2A19
        CP      (IX+$02)
        JR      Z,$29B8
        INC     C
        LD      ($4ED6),HL
        LD      HL,($4ED8)
        LD      A,(IX+$00)
        AND     $0C
        LD      DE,$0000
        JR      Z,$29D2
        LD      DE,$FFC0
        SUB     $04
        JR      Z,$29D2
        LD      DE,$0040
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,$2A19
        CP      $58
        JR      NC,$2A19
        CP      (IX+$04)
        JR      Z,$29E2
        INC     C
        LD      ($4ED8),HL
        DEC     C
        RET     M
        CALL    $2A44
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$38F8
        JR      Z,$2A04
        LD      HL,$3900
        JP      $265A
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,$29EA
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET     
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     3,(HL)
        CALL    $2A52
        CALL    $2A5D
        CALL    $3154
        LD      HL,$0913
        LD      DE,$090F
        CALL    $2A63
        CALL    $2DA9
        LD      BC,$0005
        CALL    $2E8A
        JR      $29EA

NATIVE_2A44:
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

NATIVE_2A52:
        LD      A,(IX+$00)
        AND     $F0
        OR      $40
        LD      (IX+$00),A
        RET     

NATIVE_2A5D:
        LD      HL,$090C
        LD      DE,$0508
        LD      IX,$4ED5
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET     

NATIVE_2A6E:
        EXX     
        LD      D,$00
        CALL    NATIVE_2A8F
        LD      HL,$2A9E
        ADD     HL,DE
        RRCA    
        RRCA    
        RRCA    
        AND     $1F
        SYSTEM  INDEXB
        LD      E,A
        LD      A,($4F11)
        INC     A
        LD      HL,$0000

NATIVE_2A87:
        ADD     HL,DE
        DEC     A
        JR      NZ,NATIVE_2A87
        PUSH    HL
        EXX     
        POP     DE
        RET     

NATIVE_2A8F:
        LD      HL,$4F36
        BIT     7,(HL)
        LD      E,D
        RET     NZ
        LD      E,$08
        BIT     6,(HL)
        RET     Z
        LD      E,$10
        RET     

;*******************************************************************************
; Indexed object scale values.
;*******************************************************************************
OBJECT_SCALE_TABLE:
        DB      $01,$01,$01,$01,$02,$02,$02,$02
        DB      $02,$02,$02,$02,$02,$02,$02,$03
        DB      $03,$03,$03,$03,$04,$04,$04,$04
        DB      $05,$05,$06,$07,$08,$09,$0A,$0C
        DB      $10,$15,$20

NATIVE_2AC1:
        LD      IX,$4E60
        LD      A,(IX+$00)
        AND     $90
        CP      $80
        RET     NZ
        LD      IY,$4ED5
        BIT     7,(IY+$00)
        RET     Z
        RST     $08
        AND     $01
        INC     A
        LD      ($4FD7),A
        LD      C,$00
        LD      A,(IX+$03)
        CP      (IY+$02)
        JR      NC,NATIVE_2AF7
        LD      A,(IX+$05)
        SUB     (IY+$04)
        JR      Z,NATIVE_2AF7
        BIT     7,E
        LD      C,$04
        JR      C,NATIVE_2AF7
        LD      C,$08

NATIVE_2AF7:
        LD      A,(IY+$00)
        AND     $F3
        OR      C
        LD      (IY+$00),A
        LD      A,(IY+$02)
        CP      $10
        RET     C
        CP      (IX+$03)
        RET     C
        LD      A,(IY+$04)
        SUB     (IX+$05)
        ADD     A,$0A
        CP      $14
        RET     NC
        CALL    NATIVE_2FF7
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

NATIVE_2B33:
        LD      HL,$4F0E
        LD      A,($4E61)
        LD      C,A
        RRA
        RRA
        CALL    NATIVE_2B41
        LD      A,C
        INC     HL

NATIVE_2B41:
        AND     $03
        JR      NZ,NATIVE_2B51
        LD      A,(HL)
        AND     A
        RET     Z
        RLA
        LD      A,$01
        JR      C,NATIVE_2B4F
        LD      A,$FF

NATIVE_2B4F:
        JR      NATIVE_2B62

NATIVE_2B51:
        DEC     A
        LD      A,(HL)
        RLA
        JR      NZ,NATIVE_2B5D
        CALL    NC,NATIVE_2B59

NATIVE_2B59:
        LD      A,$FF
        JR      NATIVE_2B62

NATIVE_2B5D:
        CALL    C,NATIVE_2B60

NATIVE_2B60:
        LD      A,$01

NATIVE_2B62:
        ADD     A,(HL)
        CP      $21
        JR      C,NATIVE_2B6A
        CP      $E0
        RET     C

NATIVE_2B6A:
        LD      (HL),A
        RET

NATIVE_2B6C:
        LD      HL,$400C
        LD      DE,$3940
        CALL    $33D1
        LD      HL,$4F25
        CALL    NATIVE_2EB2
        LD      A,(HL)
        LD      E,$28
        LD      C,$04
        JR      NATIVE_2B9E

;*******************************************************************************
; Draw display patterns and prepare character output.
;*******************************************************************************

DRAW_PLAYER_STATUS:
        LD      HL,$4044
        LD      DE,$3BF6
        CALL    $33D1
        LD      HL,$4022
        LD      DE,$3C56
        CALL    $33D1
        CALL    UPDATE_PLAYER_MOVEMENT

NATIVE_2B97:
        LD      A,($4EF9)
        LD      E,$80
        LD      C,$08

NATIVE_2B9E:
        OR      $30
        LD      D,$00
        DI
        RST     $38
        DB      $32
        RET

;*******************************************************************************
; Update player state, coordinate deltas and bounds.
;*******************************************************************************

UPDATE_PLAYER_MOVEMENT:
        LD      A,($4EE7)
        LD      E,$68
        LD      C,$0C
        JR      $2B9E

NATIVE_2BAF:
        LD      IX,$4E60
        LD      (IX+$00),$E0
        LD      (IX+$03),$04
        LD      (IX+$05),$0F
        LD      (IX+$06),$02
        XOR     A
        LD      ($4F0E),A
        LD      ($4F0F),A
        LD      (IX+$01),A
        RET     

NATIVE_2BCE:
        LD      (IX+$07),$08
        DEC     (IX+$06)
        JP      P,NATIVE_2D25
        LD      (IX+$00),$00
        SET     7,(IX+$08)
        LD      A,$02
        LD      ($4FDA),A
        LD      HL,$4F25
        CALL    $2EB2
        DEC     (HL)
        RET     
        LD      IX,$4E60
        BIT     7,(IX+$08)
        RET     NZ
        BIT     7,(IX+$00)
        RET     Z
        BIT     4,(IX+$00)
        JR      NZ,NATIVE_2BCE
        BIT     3,(IX+$08)
        CALL    NZ,NATIVE_2D71
        BIT     5,(IX+$00)
        CALL    NZ,NATIVE_2D48
        LD      HL,$0000
        LD      D,H
        LD      E,L
        EXX     
        LD      D,(IX+$05)
        LD      E,(IX+$03)
        BIT     5,(IX+$00)
        JP      NZ,NATIVE_2CC2
        LD      A,($4F0D)
        BIT     4,A
        JR      Z,NATIVE_2C79
        LD      A,E
        SUB     $03
        CP      $03
        JR      NC,NATIVE_2C3F
        LD      A,D
        SUB     $0E
        CP      $03
        JR      NC,NATIVE_2C3F
        LD      HL,$4F0D
        RES     4,(HL)
        JP      NATIVE_2BAF

NATIVE_2C3F:
        LD      A,E
        SUB     $04
        PUSH    AF
        JR      NC,NATIVE_2C47
        NEG     

NATIVE_2C47:
        LD      E,A
        LD      A,D
        SUB     $0F
        PUSH    AF
        JR      NC,NATIVE_2C50
        NEG     

NATIVE_2C50:
        LD      H,A
        CP      E
        PUSH    AF
        JR      C,NATIVE_2C57
        LD      H,E
        LD      E,A

NATIVE_2C57:
        LD      A,H
        AND     A
        JR      Z,NATIVE_2C66
        XOR     A
        LD      L,A
        LD      D,A
        CALL    NATIVE_2545
        XOR     A

NATIVE_2C62:
        INC     A
        ADD     HL,DE
        JR      C,NATIVE_2C62

NATIVE_2C66:
        LD      L,A
        LD      DE,$0100
        LD      H,E
        POP     AF
        JR      NC,NATIVE_2C6F
        EX      DE,HL

NATIVE_2C6F:
        POP     AF
        CALL    NC,NATIVE_2545
        POP     AF
        CALL    NC,NATIVE_2DD3
        JR      NATIVE_2CC1

NATIVE_2C79:
        LD      A,E
        CP      $08
        JR      C,NATIVE_2CC2
        SUB     $2E
        JR      NC,NATIVE_2C84
        NEG     

NATIVE_2C84:
        CP      E
        JR      NC,NATIVE_2C88
        LD      A,E

NATIVE_2C88:
        CALL    NATIVE_2A6E
        EXX     
        LD      A,$A0
        SUB     (IX+$03)
        LD      C,A
        LD      A,$2E
        SUB     (IX+$05)
        PUSH    AF
        JR      NC,NATIVE_2C9C
        NEG     

NATIVE_2C9C:
        LD      B,A
        CP      C
        PUSH    AF
        JR      C,NATIVE_2CA3
        LD      B,C
        LD      C,A

NATIVE_2CA3:
        LD      E,D
        LD      A,B
        SRL     A
        JR      Z,NATIVE_2CB9
        ADD     A,C
        LD      C,$00

NATIVE_2CAC:
        INC     C
        SUB     B
        JR      C,NATIVE_2CAC
        LD      B,C
        LD      A,L
        LD      C,$00

NATIVE_2CB4:
        INC     C
        SUB     B
        JR      C,NATIVE_2CB4
        LD      E,C

NATIVE_2CB9:
        POP     AF
        JR      C,NATIVE_2CBD
        EX      DE,HL

NATIVE_2CBD:
        POP     AF
        CALL    C,NATIVE_2545

NATIVE_2CC1:
        EXX     

NATIVE_2CC2:
        LD      C,$00
        LD      A,($4F0E)
        CALL    $2DC0
        EXX     
        PUSH    HL
        EXX     
        POP     DE
        ADD     HL,DE
        LD      DE,($4E62)
        ADD     HL,DE
        LD      A,H
        CP      $98
        JR      NC,NATIVE_2CE2
        CP      (IX+$03)
        JR      Z,NATIVE_2CDF
        INC     C

NATIVE_2CDF:
        LD      ($4E62),HL

NATIVE_2CE2:
        LD      A,($4F0F)
        CALL    $2DC0
        EXX     
        PUSH    DE
        EXX     
        POP     DE
        ADD     HL,DE
        LD      DE,($4E64)
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,NATIVE_2D04
        CP      $55
        JR      NC,NATIVE_2D04
        CP      (IX+$05)
        JR      Z,NATIVE_2D01
        INC     C

NATIVE_2D01:
        LD      ($4E64),HL

NATIVE_2D04:
        BIT     6,(IX+$00)
        RES     6,(IX+$00)
        JR      NZ,NATIVE_2D10
        DEC     C
        RET     M

NATIVE_2D10:
        LD      A,($4F0D)
        BIT     4,A
        JR      NZ,NATIVE_2D25
        LD      A,(IX+$01)
        AND     $0F
        JR      Z,NATIVE_2D25
        SYSSUK  INDEXB
        DW      $2D9E
        LD      (IX+$06),A

NATIVE_2D25:
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      A,(IX+$06)
        LD      BC,$0008
        LD      HL,$38B0
        BIT     4,(IX+$00)
        JR      Z,NATIVE_2D45
        PUSH    DE
        SYSSUK  INDEXW
        DW      $2D8F
        POP     HL
        ADD     HL,DE
        EX      DE,HL
        LD      HL,$38C0

NATIVE_2D45:
        JP      $265A

NATIVE_2D48:
        LD      A,(IX+$03)
        CP      $05
        JR      C,NATIVE_2D58
        LD      HL,$4F0D
        BIT     6,(HL)
        RES     6,(HL)
        JR      NZ,NATIVE_2D65

NATIVE_2D58:
        CP      $10
        RET     C
        RES     5,(IX+$00)

NATIVE_2D5F:
        LD      HL,$4F12
        SET     1,(HL)
        RET     

NATIVE_2D65:
        BIT     2,(HL)
        JP      Z,$31CE
        LD      HL,$4FDE
        SET     5,(HL)
        JR      NATIVE_2D5F

NATIVE_2D71:
        RES     3,(IX+$08)
        BIT     5,(IX+$00)
        RET     NZ
        LD      A,($4F0D)
        BIT     4,A
        RET     NZ
        SET     4,(IX+$00)
        LD      (IX+$06),$08
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     2,(HL)
        POP     HL
        RET     

;*******************************************************************************
; Indexed movement values.
;*******************************************************************************
PLAYER_MOVEMENT_LOOKUP:
        DB      $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
        DB      $FD,$FD,$FF,$FF,$01,$01,$03,$03
        DB      $00,$04,$00,$06,$07,$05,$00,$02
        DB      $01,$03

NATIVE_2DA9:
        LD      IY,$4E60
        LD      A,C
        SUB     (IY+$03)
        ADD     A,H
        CP      L
        RET     NC
        LD      A,B
        SUB     (IY+$05)
        ADD     A,D
        CP      E
        RET     NC
        SET     3,(IY+$08)
        RET     

;*******************************************************************************
; Signed movement arithmetic.
;*******************************************************************************
SIGNED_MOVEMENT_HELPER:
        LD      HL,$4F0D
        BIT     4,(HL)
        LD      HL,$0000
        RET     NZ
        AND     A
        RET     Z
        JP      P,$2DD9
        NEG     
        CALL    $2DD9

NATIVE_2DD3:
        EX      DE,HL
        CALL    NATIVE_2545
        EX      DE,HL
        RET     

NATIVE_2DD9:
        LD      DE,$0008

NATIVE_2DDC:
        ADD     HL,DE
        DEC     A
        JR      NZ,NATIVE_2DDC
        RET     

NATIVE_2DE1:
        LD      HL,$4F12
        LD      A,(HL)
        AND     A
        RET     Z
        RRA
        JR      C,NATIVE_2E29
        RRA
        LD      DE,RAM_SOUND_EVENTS_LOW
        JR      C,NATIVE_2E1B
        RRA
        JR      C,NATIVE_2E32
        SET     2,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

NATIVE_2DFA:
        LD      ($4F1F),A
        LD      A,$20
        OUT     (MAGIC),A
        LD      HL,$0168
        LD      DE,$3860
        LD      C,$13

NATIVE_2E09:
        LD      B,$04

NATIVE_2E0B:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2E0B
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,NATIVE_2E09
        RET

NATIVE_2E1B:
        LD      (HL),$00
        EX      DE,HL
        SET     1,(HL)
        LD      HL,$4FDE
        SET     6,(HL)
        LD      A,$26
        JR      NATIVE_2DFA

NATIVE_2E29:
        RES     0,(HL)
        SET     2,(HL)
        LD      DE,$7D63
        JR      NATIVE_2E39

NATIVE_2E32:
        RES     2,(HL)
        SET     0,(HL)
        LD      DE,$637D

NATIVE_2E39:
        LD      C,$02
        JR      Z,$2E3F
        LD      C,$06

;*******************************************************************************
; Write D and E to successive output ports.
;*******************************************************************************

WRITE_OUTPUT_PAIR:
        OUT     (C),D
        INC     C
        OUT     (C),E
        RET

NATIVE_2E45:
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

;*******************************************************************************
; Restart service: random value masked to two bits
;*******************************************************************************

RST08_RANDOM_2BIT:
        RST     $38
        DB      RANGED+1,$00
        AND     $03
        RET

;*******************************************************************************
; Display packed decimal player values using inline UPI operands.
;*******************************************************************************

DISPLAY_PLAYER_COUNTS:
        RST     $38
        DB      DISNUM+1,$00,$55,$08,$84
        DW      $4F2A
        LD      A,($4FF3)
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$28,$55,$04,$84
        DW      $4F2C
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$50,$55,$0C,$84
        DW      $4F2E
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$78,$55,$04,$84
        DW      $4F30
        RET

NATIVE_2E8A:
        CALL    NATIVE_2EAF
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
        LD      HL,$4FDE
        SET     7,(HL)
        RET

;*******************************************************************************
; Prepare and display numeric value through the BIOS.
;*******************************************************************************

DISPLAY_SCORE_VALUE:
        CALL    $2EAF
        ADD     HL,DE
        LD      BC,$C408
        LD      DE,$0148
        LD      IX,$020D
        DI      
        SYSTEM  DISNUM
        RET     

NATIVE_2EAF:
        LD      HL,$4F28

NATIVE_2EB2:
        LD      A,($4F25)
        LD      E,A
        LD      D,$00
        ADD     HL,DE
        RET

UPDATE_RANDOMIZED_PLAYER_STATE:
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F1F
        RST     $38
        DB      RANGED+1,$00
        AND     $07
        LD      ($4F11),A
        LD      B,A
        INC     B
        XOR     A
        SCF

BUILD_RANDOM_STATE_MASK:
        RLA
        DJNZ    BUILD_RANDOM_STATE_MASK
        LD      ($4F10),A
        AND     (HL)
        JR      NZ,$2EC1
        LD      A,($4F11)
        SYSSUK  INDEXB
        DW      $2F06
        OUT     (COL1R),A
        CALL    $2F1E
        CALL    $286F
        CALL    $2874
        LD      A,($4F11)
        SYSSUK  INDEXB
        DW      $2F0E
        LD      ($4EE7),A
        LD      A,($4F11)
        SYSSUK  INDEXB
        DW      $2F16
        LD      ($4EF9),A
        XOR     A
        LD      ($4F0D),A
        CALL    EVENT_CLEAR_B
        JP      $2B82

;*******************************************************************************
; Indexed state values.
;*******************************************************************************
PLAYER_STATE_LOOKUP:
        DB      $07,$17,$27,$37,$C7,$D7,$E7,$F7
        DB      $02,$02,$03,$03,$04,$04,$05,$05
        DB      $02,$02,$02,$03,$03,$03,$04,$04

NATIVE_2F1E:
        DI
        LD      A,$04
        OUT     (XPAND),A
        LD      A,$28
        OUT     (MAGIC),A
        LD      A,($4F11)
        RLCA
        RLCA
        RLCA
        SYSSUK  INDEXB
        DW      $2F57
        PUSH    HL
        LD      HL,$0756
        LD      DE,$FFD7
        EXX
        LD      HL,$077E
        LD      DE,$0027
        LD      A,$FF

NATIVE_2F41:
        EX      (SP),HL
        LD      B,(HL)
        INC     HL
        EX      (SP),HL

NATIVE_2F45:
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
        DJNZ    NATIVE_2F45
        SRL     A
        JR      NZ,NATIVE_2F41
        POP     HL
        RET

;*******************************************************************************
; Indexed movement lookup values.
;*******************************************************************************

MOVEMENT_LOOKUP_TABLE:
        DB      $07,$07,$06,$06,$05,$05,$04,$04
        DB      $07,$06,$06,$05,$05,$04,$04,$03
        DB      $06,$06,$05,$05,$04,$04,$03,$03
        DB      $06,$05,$05,$04,$04,$03,$03,$02
        DB      $05,$05,$04,$04,$03,$03,$02,$02
        DB      $04,$04,$04,$03,$03,$03,$02,$01
        DB      $04,$04,$03,$03,$02,$02,$01,$01
        DB      $03,$03,$03,$02,$02,$01,$01,$01

PLAYER_1_TRIGGER:
        LD      E,$01
        JR      CHECK_TRIGGER_PLAYER
PLAYER_2_TRIGGER:
        LD      E,$02
        JR      CHECK_TRIGGER_PLAYER
PLAYER_3_TRIGGER:
        LD      E,$03
        JR      CHECK_TRIGGER_PLAYER
PLAYER_4_TRIGGER:
        LD      E,$04

CHECK_TRIGGER_PLAYER:
        LD      A,($4F25)
        CP      E
        RET     NZ
        BIT     4,B
        RET     Z
        LD      A,($4F0D)
        BIT     4,A
        RET     NZ
        LD      IY,$4E60
        BIT     4,(IY+$00)
        RET     NZ
        CALL    $2FF7
        RET     NZ
        BIT     5,(IY+$00)
        RET     NZ
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     1,(HL)
        LD      A,(IY+$06)
        OR      $80
        LD      (IX+$00),A
        AND     $07
        SYSSUK  INDEXW
        DW      $2FE7
        LD      A,E
        ADD     A,(IY+$03)
        LD      (IX+$01),A
        LD      A,D
        ADD     A,(IY+$05)
        LD      (IX+$02),A
        RET

        DB      $03,$FC,$0A,$FC,$0A,$03,$0A,$0A
        DB      $03,$0A,$FD,$0A,$FC,$03,$FC,$FC

NATIVE_2FF7:
        LD      IX,$4E73
        LD      B,$08
        LD      DE,$000A

NATIVE_3000:
        BIT     7,(IX+$00)
        RET     Z
        ADD     IX,DE
        DJNZ    NATIVE_3000
        RET

NATIVE_300A:
        LD      HL,$4E73
        LD      B,$08

NATIVE_300F:
        CALL    NATIVE_3028
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_300F
        RET

NATIVE_3019:
        LD      HL,$4E76
        LD      B,$08

NATIVE_301E:
        CALL    NATIVE_3084
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_301E
        RET

NATIVE_3028:
        LD      A,(HL)
        AND     $E0
        CP      $80
        RET     NZ
        PUSH    HL
        LD      A,(HL)
        AND     $07
        LD      E,A
        LD      D,$00
        PUSH    HL
        BIT     3,(HL)
        LD      HL,$3074
        ADD     HL,DE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        JR      Z,NATIVE_3046
        SRA     D
        SRA     E

NATIVE_3046:
        POP     HL
        INC     HL
        LD      A,(HL)
        ADD     A,E
        CP      $A0
        JR      NC,$3070
        LD      (HL),A
        LD      E,A
        INC     HL
        LD      A,(HL)
        ADD     A,D
        CP      $08
        JR      C,$3070
        CP      $5B
        JR      NC,$3070
        LD      (HL),A
        LD      D,A
        INC     HL
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_3066
        INC     HL
        INC     HL
        INC     HL

NATIVE_3066:
        CALL    NATIVE_2683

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
; Eight signed coordinate-delta pairs.
;*******************************************************************************

OBJECT_DELTA_TABLE:
        DB      $00,$FE,$02,$FE,$02,$00,$02,$02
        DB      $00,$02,$FE,$02,$FE,$00,$FE,$FE

NATIVE_3084:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,$30AC
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,(INTST)
        CALL    $30AC
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        PUSH    HL
        POP     IX
        SET     5,(IX-$03)
        RET

;*******************************************************************************
; Select descriptor offset and initialize a byte through its pointer.
;*******************************************************************************

OBJECT_SET_MAGIC_POINTER:
        BIT     4,(HL)
        LD      DE,$0003
        JR      Z,NATIVE_30B4
        ADD     HL,DE

NATIVE_30B4:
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
; Walk indexed object records and update state.
;*******************************************************************************

UPDATE_OBJECT_POOL:
        LD      IY,$4E73
        LD      B,$08

NATIVE_30C6:
        PUSH    BC
        CALL    NATIVE_30D3
        POP     BC
        LD      DE,$000A
        ADD     IY,DE
        DJNZ    NATIVE_30C6
        RET     

NATIVE_30D3:
        LD      B,(IY+$00)
        BIT     7,B
        RET     Z
        BIT     7,(IY+$03)
        RET     NZ
        BIT     6,B
        JR      NZ,NATIVE_310A
        BIT     5,B
        RET     Z
        LD      A,(IY+$01)
        CP      $98
        JR      C,NATIVE_3113
        LD      HL,$4F0D
        BIT     1,(HL)
        JR      Z,NATIVE_310A
        BIT     5,(HL)
        JR      NZ,NATIVE_310A
        LD      A,(IY+$02)
        SUB     $2D
        CP      $02
        JR      NC,NATIVE_310A
        SET     5,(HL)
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     3,(HL)
        CALL    NATIVE_286F

NATIVE_310A:
        LD      (IY+$00),$00
        SET     7,(IY+$03)
        RET     

NATIVE_3113:
        CALL    $2394
        CALL    NATIVE_314D
        CALL    NATIVE_254D
        CALL    NATIVE_314D
        CALL    NATIVE_2832
        CALL    NATIVE_314D
        CALL    NATIVE_2A5D
        CALL    NATIVE_314D
        RES     5,(IY+$00)
        LD      BC,$0709
        LD      IX,$4E60
        LD      A,(IX+$03)
        SUB     (IY+$01)
        ADD     A,B
        CP      C
        RET     NC
        LD      A,(IX+$05)
        SUB     (IY+$02)
        ADD     A,B
        CP      C
        RET     NC
        SET     3,(IX+$08)
        RET     

NATIVE_314D:
        BIT     7,(IX+$00)
        RET     Z
        JR      $316D

NATIVE_3154:
        LD      IY,$4E73
        EXX     
        LD      B,$08
        LD      DE,$000A

NATIVE_315E:
        EXX     
        CALL    $3168
        EXX     
        ADD     IY,DE
        DJNZ    NATIVE_315E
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

NATIVE_3184:
        LD      A,$F4
        OUT     (COL1R),A
        CALL    NATIVE_2F1E
        LD      A,$08
        LD      ($4F12),A
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F1F
        LD      A,($4F10)
        LD      (HL),A
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F31
        INC     (HL)
        PUSH    AF
        SYSSUK  INDEXW
        DW      $3212
        LD      B,D
        LD      C,E
        CALL    NATIVE_2E8A
        POP     AF
        LD      HL,RAM_SOUND_EVENTS_LOW
        CP      $03
        JR      NZ,NATIVE_31CC
        INC     HL
        PUSH    HL
        LD      A,$0F
        LD      ($4FD8),A
        LD      HL,$4F25
        CALL    NATIVE_2EB2
        INC     (HL)
        CALL    NATIVE_2B6C
        LD      HL,$4F0D
        SET     2,(HL)
        POP     HL

NATIVE_31CC:
        SET     5,(HL)
        DI
        LD      A,($4F0D)
        BIT     2,A
        LD      HL,$3222
        JR      Z,NATIVE_31DC
        LD      HL,$3245

NATIVE_31DC:
        LD      DE,$0C20
        LD      C,$64
        RST     $38
        DB      $34
        RST     $38
        DB      STRDIS+1,$24,$1C,$24
        DW      $3229
        RST     $38
        DB      STRDIS+1,$24,$2C,$68
        DW      $3234
        LD      A,($4F25)
        SYSSUK  INDEXB
        DW      $4F31
        SYSSUK  INDEXW
        DW      $3212
        LD      DE,$3C34
        LD      BC,$8368
        RST     $38
        DB      $36
        LD      A,($4F0D)
        BIT     2,A
        RET     Z
        RST     $38
        DB      STRDIS+1,$24,$52,$2C
        DW      $323A
        RET

;*******************************************************************************
; Eight packed decimal bonus values.
;*******************************************************************************
BONUS_VALUE_TABLE:
        DW      $0025
        DW      $0050
        DW      $0075
        DW      $0100
        DW      $0125
        DW      $0150
        DW      $0175
        DW      $0200

TEXT_PLANET:
        DB      "PLANET",0

TEXT_SURRENDERS:
        DB      "SURRENDERS",0

TEXT_BONUS:
        DB      "BONUS",0

TEXT_EXTRA_SHIP:
        DB      "EXTRA SHIP",0

TEXT_SYSTEM:
        DB      "SYSTEM",0

;*******************************************************************************
; Initialize moving object records and randomized coordinates.
;*******************************************************************************

INITIALIZE_MOVING_RECORDS:
        LD      IX,$4DC0
        LD      B,$10

NATIVE_3252:
        PUSH    BC
        CALL    NATIVE_3262
        CALL    UPDATE_MOVING_RECORD
        POP     BC
        LD      DE,$0015
        ADD     IX,DE
        DJNZ    NATIVE_3252
        RET     

NATIVE_3262:
        BIT     7,(IX+$00)
        RET     NZ
        RST     $38
        DB      RANGED+1,$00
        AND     $3F
        ADD     A,$30
        LD      (IX+$04),A
        SUB     $50
        PUSH    AF
        JR      NC,NATIVE_3278
        NEG     

NATIVE_3278:
        LD      E,A
        RST     $38
        DB      RANGED+1,$00
        AND     $1F
        ADD     A,$12
        LD      (IX+$08),A
        SUB     $22
        PUSH    AF
        JR      NC,NATIVE_328A
        NEG     

NATIVE_328A:
        CP      E
        JR      C,NATIVE_3297
        LD      D,E
        CALL    SIGNED_SCALE_HELPER
        LD      D,A
        LD      HL,$0100
        JR      NATIVE_32A1

NATIVE_3297:
        LD      D,A
        LD      A,E
        CALL    SIGNED_SCALE_HELPER
        LD      L,E
        LD      H,A
        LD      DE,$0100

NATIVE_32A1:
        POP     AF
        CALL    C,NATIVE_2DD3
        LD      (IX+$05),L
        LD      (IX+$06),H
        POP     AF
        CALL    C,NATIVE_2545
        LD      (IX+$01),E
        LD      (IX+$02),D

NATIVE_32B5:
        RST     $08
        JR      Z,NATIVE_32B5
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

NATIVE_32C9:
        EX      DE,HL
        ADD     HL,HL
        EX      DE,HL
        ADC     HL,HL
        PUSH    HL
        ADD     HL,BC
        JR      NC,NATIVE_32D4
        EX      (SP),HL
        INC     DE

NATIVE_32D4:
        POP     HL
        DEC     A
        JR      NZ,NATIVE_32C9
        SRL     E
        SRL     E
        SRL     E
        SRL     E
        RET

;*******************************************************************************
; Update both coordinate pairs and enforce boundaries.
;*******************************************************************************

UPDATE_MOVING_RECORD:
        BIT     7,(IX+$00)
        RET     Z
        BIT     7,(IX+$0A)
        RET     NZ
        LD      C,$00
        LD      L,(IX+$01)
        LD      H,(IX+$02)
        BIT     7,H
        LD      DE,$0200
        CALL    NZ,NATIVE_2545
        ADD     HL,DE
        LD      (IX+$01),L
        LD      (IX+$02),H
        LD      E,(IX+$03)
        LD      D,(IX+$04)
        ADD     HL,DE
        LD      A,H
        CP      $10
        JR      C,NATIVE_3373
        CP      $80
        JR      NC,NATIVE_3373
        CP      (IX+$04)
        JR      Z,NATIVE_3318
        INC     C

NATIVE_3318:
        LD      (IX+$03),L
        LD      (IX+$04),H
        LD      L,(IX+$05)
        LD      H,(IX+$06)
        BIT     7,H
        LD      DE,$0100
        CALL    NZ,NATIVE_2545
        ADD     HL,DE
        LD      (IX+$05),L
        LD      (IX+$06),H
        LD      E,(IX+$07)
        LD      D,(IX+$08)
        ADD     HL,DE
        LD      A,H
        CP      $03
        JR      C,NATIVE_3373
        CP      $43
        JR      NC,NATIVE_3373
        CP      (IX+$08)
        JR      Z,NATIVE_3349
        INC     C

NATIVE_3349:
        LD      (IX+$07),L
        LD      (IX+$08),H
        DEC     C
        RET     M
        LD      A,($4F13)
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
        LD      HL,$337A
        JP      $265A

NATIVE_3373:
        LD      (IX+$00),$00
        SET     7,(IX+$0A)
        RET     

;*******************************************************************************
; Three pointers to moving-record descriptors.
;*******************************************************************************
MOVING_RECORD_DESCRIPTOR_POINTERS:
        DW      $3382
        DW      $3385
        DW      $3388

;*******************************************************************************
; Three three-byte graphics descriptors.
;*******************************************************************************
MOVING_RECORD_DESCRIPTORS:
        DB      $01,$01,$40,$01,$01,$80,$01,$01
        DB      $C0

NATIVE_338B:
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_3397
        DEC     (HL)
        RET

;*******************************************************************************
; Decrement a nonzero record byte.
;*******************************************************************************
DECREMENT_NONZERO_RECORD:
        LD      A,(HL)
        AND     A
        JR      Z,$3397
        DEC     (HL)

NATIVE_3397:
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
        CALL    NZ,$33BB
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,(INTST)
        CALL    $33BB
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
        JR      Z,NATIVE_33C3
        ADD     HL,DE

NATIVE_33C3:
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

NATIVE_33DE:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_33E2:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_33E2
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_33DE
        RET

;*******************************************************************************
; Calculate relative object coordinates and render state.
;*******************************************************************************

CALCULATE_RELATIVE_OBJECT:
        LD      IX,$4EF8
        LD      A,(IX+$00)
        LD      B,A
        AND     $C0
        CP      $80
        RET     NZ
        LD      A,B
        RRA     
        RRA     
        AND     $03
        SYSSUK  INDEXB
        DW      $348C
        LD      B,A
        LD      IY,$4E60
        LD      A,(IX+$03)
        SUB     (IY+$03)
        LD      E,$00
        JR      NC,NATIVE_341A
        ADD     A,B
        JR      C,NATIVE_341A
        SET     0,E
        NEG     

NATIVE_341A:
        LD      D,A
        CP      $16
        JR      NC,NATIVE_3421
        SET     2,E

NATIVE_3421:
        LD      A,(IX+$04)
        SUB     (IY+$05)
        JR      NC,NATIVE_3430
        ADD     A,B
        JR      C,NATIVE_3430
        SET     1,E
        NEG     

NATIVE_3430:
        CP      $16
        JR      NC,NATIVE_3436
        SET     3,E

NATIVE_3436:
        EX      AF,AF'
        LD      C,$80
        LD      A,E
        AND     $0C
        CP      $0C
        JR      NZ,NATIVE_3442
        SET     5,C

NATIVE_3442:
        EX      AF,AF'
        SRL     B
        CP      D
        JR      C,NATIVE_3467
        SET     4,C
        LD      A,(IX+$04)
        BIT     1,E
        JR      Z,NATIVE_3457
        ADD     A,B
        ADD     A,B
        ADD     A,$02
        JR      NATIVE_345F

NATIVE_3457:
        SUB     $0A
        BIT     5,C
        JR      Z,NATIVE_345F
        SUB     $08

NATIVE_345F:
        LD      D,A
        LD      A,(IX+$03)
        ADD     A,B
        LD      E,A
        JR      NATIVE_3482

NATIVE_3467:
        LD      A,(IX+$03)
        BIT     0,E
        JR      Z,NATIVE_3474
        ADD     A,B
        ADD     A,B
        ADD     A,$06
        JR      NATIVE_347C

NATIVE_3474:
        SUB     $0E
        BIT     5,C
        JR      Z,NATIVE_347C
        SUB     $08

NATIVE_347C:
        LD      E,A
        LD      A,(IX+$04)
        ADD     A,B
        LD      D,A

NATIVE_3482:
        LD      HL,$4F09
        PUSH    HL
        CALL    $2683
        POP     HL
        LD      (HL),C
        RET     

;*******************************************************************************
; Four object offset values.
;*******************************************************************************
OBJECT_OFFSET_VALUES:
        DB      $02,$04,$06,$08

;*******************************************************************************
; Advance pattern state and test the intercept register.
;*******************************************************************************

UPDATE_PATTERN_FLAGS:
        LD      A,(HL)
        AND     $07
        JP      Z,NATIVE_3497
        INC     (HL)

NATIVE_3497:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,NATIVE_34B2
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,(INTST)
        PUSH    HL
        CALL    NATIVE_34B2
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

NATIVE_34B2:
        BIT     4,(HL)
        JR      Z,NATIVE_34CB
        LD      DE,$34F4
        BIT     5,(HL)
        LD      A,$08
        JR      Z,NATIVE_34C1
        LD      A,$10

NATIVE_34C1:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      NATIVE_34DE

NATIVE_34CB:
        LD      DE,$34EC
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,NATIVE_34DA
        LD      C,$24
        LD      A,$04

NATIVE_34DA:
        EXX
        LD      B,$02
        EXX

NATIVE_34DE:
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
        JP      $33DE

;*******************************************************************************
; Pattern rendering mode values.
;*******************************************************************************

RENDER_MODE_DATA:
        DB      $A0,$A2,$0A,$08,$0A,$08,$A0,$A2
        DB      $20,$20,$80,$80,$20,$20,$80,$20
        DB      $20,$20,$80,$80,$20,$20,$80,$20

;*******************************************************************************
; Twelve fill bytes preceding the sound event table.
;*******************************************************************************

SOUND_TABLE_FILL:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF
; Bank 1
SOUND_EVENT_00:
        DB      $02
        DW      SOUND_STREAM_3582
SOUND_EVENT_01:
        DB      $01
        DW      SOUND_STREAM_358E
SOUND_EVENT_02:
        DB      $03
        DW      SOUND_STREAM_3645
SOUND_EVENT_03:
        DB      $02
        DW      SOUND_STREAM_35F9
SOUND_EVENT_04:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_05:
        DB      $02
        DW      SOUND_STREAM_35A9
SOUND_EVENT_06:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_07:
        DB      $02
        DW      SOUND_STREAM_3558
; Bank 2
SOUND_EVENT_08:
        DB      $02
        DW      SOUND_STREAM_361D
SOUND_EVENT_09:
        DB      $02
        DW      SOUND_STREAM_35ED
SOUND_EVENT_10:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_11:
        DB      $02
        DW      SOUND_STREAM_3660
SOUND_EVENT_12:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_13:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_14:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_15:
        DB      $02
        DW      SOUND_STREAM_3558
; Bank 3
SOUND_EVENT_16:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_17:
        DB      $03
        DW      SOUND_STREAM_359A
SOUND_EVENT_18:
        DB      $02
        DW      SOUND_STREAM_361D
SOUND_EVENT_19:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_20:
        DB      $02
        DW      SOUND_STREAM_3609
SOUND_EVENT_21:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_22:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_23:
        DB      $02
        DW      SOUND_STREAM_3558

SOUND_STREAM_3558:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35B5
        DB      SND_YIELD,$1E
        DB      SND_END

;*******************************************************************************
; Original sound-adjacent records, including count/address/payload-like values; runtime reachability unestablished.
;*******************************************************************************
SOUND_REGION_RECORDS_355E:
        DB      $08,$BD,$35,$0C,$68,$0D,$08,$C5
        DB      $35,$0C,$42,$03,$37,$02,$85,$01
        DB      $5E,$0C,$16,$03,$34,$02,$7E,$01
        DB      $54,$0C,$34,$03,$3E,$02,$A8,$01
        DB      $6A,$0C,$34,$0D

SOUND_STREAM_3582:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35CD
        DB      SND_MODULATOR_1,$90,$02,$40,$C0,$00,$10
        DB      SND_YIELD,$01

SOUND_STREAM_358E:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35D5
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$60
        DB      SND_YIELD,$10
        DB      SND_JUMP
        DW      SOUND_STREAM_358E

SOUND_STREAM_359A:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35DD
        DB      SND_MODULATOR_1,$81,$01,$04,$44,$01,$17
        DB      SND_AUX_COUNTDOWN,$08
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_35A9:

;*******************************************************************************
; Original sound-adjacent bytes; runtime reachability unestablished.
;*******************************************************************************
SOUND_REGION_RECORDS_35A9:
        DB      $08,$E5,$35,$09,$84,$0F,$81,$8D
        DB      $01,$14,$0C,$02

SOUND_REGISTERS_35B5:
        DB      $00,$FF,$0F,$00,$2C,$4F,$37,$20 ; sound register image

;*******************************************************************************
; Original sound-adjacent bytes; runtime reachability unestablished.
;*******************************************************************************
SOUND_REGION_RECORDS_35BD:
        DB      $00,$FC,$0E,$81,$2C,$4F,$37,$30
        DB      $00,$FE,$0F,$81,$3E,$A8,$6A,$30

SOUND_REGISTERS_35CD:
        DB      $00,$77,$07,$00,$30,$40,$20,$80 ; sound register image

SOUND_REGISTERS_35D5:
        DB      $00,$44,$04,$00,$60,$50,$40,$40 ; sound register image

SOUND_REGISTERS_35DD:
        DB      $44,$88,$18,$00,$2A,$25,$20,$40 ; sound register image

;*******************************************************************************
; Original sound-adjacent bytes; runtime reachability unestablished.
;*******************************************************************************
SOUND_REGION_RECORDS_35E5:
        DB      $00,$66,$06,$81,$3E,$4A,$5E,$20

SOUND_STREAM_35ED:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3625
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$20
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_35F9:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_362D
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$54
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$50
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_3609:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3635
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_15,$00
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$04
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_361D:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_363D
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$20
        DB      SND_END

SOUND_REGISTERS_3625:
        DB      $00,$77,$07,$00,$30,$28,$20,$1E ; sound register image

SOUND_REGISTERS_362D:
        DB      $00,$77,$07,$00,$40,$38,$30,$50 ; sound register image

SOUND_REGISTERS_3635:
        DB      $00,$77,$07,$00,$30,$28,$20,$20 ; sound register image

SOUND_REGISTERS_363D:
        DB      $07,$77,$37,$00,$40,$30,$20,$50 ; sound register image

SOUND_STREAM_3645:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_367F
        DB      SND_MODULATOR_1,$9C,$01,$20,$60,$01,$10
        DB      SND_YIELD,$01

SOUND_STREAM_3651:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_366F
        DB      SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_3660:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3677
        DB      SND_MODULATOR_1,$83,$14,$08,$48,$10,$17
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$40
        DB      SND_END

SOUND_REGISTERS_366F:
        DB      $20,$88,$18,$00,$35,$27,$20,$40 ; sound register image

SOUND_REGISTERS_3677:
        DB      $08,$EE,$3E,$00,$90,$40,$70,$03 ; sound register image

SOUND_REGISTERS_367F:
        DB      $00,$AA,$0A,$00,$28,$13,$14,$14 ; sound register image

;*******************************************************************************
; Fill bytes and sound service entry points.
;*******************************************************************************

SOUND_ENTRY_PREFIX:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

SOUND_RESET_ENTRY:
        JP      $3769
SOUND_SELECT_ENTRY:
        JP      $3699
SOUND_TICK_ENTRY:
        JP      $37D8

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

SOUND_SELECT_36BF:
        SRL     A
        JR      C,SOUND_SELECT_36C9
        INC     DE
        INC     DE
        INC     DE
        JR      NZ,SOUND_SELECT_36BF
        RET

SOUND_SELECT_36C9:
        LD      HL,RAM_SOUND_PRIORITY
        PUSH    HL
        LD      A,(HL)
        DEC     A
        JR      NZ,SOUND_SELECT_36D7
        LD      HL,(RAM_SOUND_STREAM)
        LD      (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_36D7:
        LD      A,(DE)
        INC     HL
        POP     HL
        CP      (HL)
        RET     C
        JR      NZ,SOUND_SELECT_36E4
        LD      A,(RAM_SOUND_AUX_COUNTDOWN)
        AND     A
        RET     NZ
        LD      A,(HL)

SOUND_SELECT_36E4:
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
        CALL    SOUND_DISABLE_MODULATORS
        LD      HL,(RAM_SOUND_STREAM)
        EX      DE,HL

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

SOUND_DISABLE_MODULATORS:
        XOR     A
        LD      (RAM_SOUND_MODULATOR_1),A
        LD      (RAM_SOUND_MODULATOR_2),A
        RET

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

SOUND_JUMP_STREAM:
        EX      DE,HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        RET

SOUND_SET_AUX_COUNTDOWN:
        LD      A,(DE)
        LD      (RAM_SOUND_AUX_COUNTDOWN),A
        INC     DE
        RET

SOUND_YIELD:
        POP     HL
        LD      A,(DE)
        LD      (RAM_SOUND_COUNTDOWN),A
        INC     DE
        EX      DE,HL
        LD      (RAM_SOUND_STREAM),HL
        RET

SOUND_END_STREAM:
        POP     HL
        CALL    SOUND_CLEAR_PORTS
        LD      HL,(RAM_SOUND_SAVED_STREAM)
        LD      A,H
        OR      L
        RET     Z
        LD      (RAM_SOUND_STREAM),HL
        LD      A,$01
        LD      (RAM_SOUND_PRIORITY),A
        RET

SOUND_RESET:
        CALL    SOUND_CLEAR_PORTS
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      H,A
        LD      L,A
        LD      (RAM_SOUND_SAVED_STREAM),HL
        RET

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

SOUND_SETUP_MODULATOR_1:
        LD      HL,RAM_SOUND_MODULATOR_1
        JR      SOUND_3789

SOUND_SETUP_MODULATOR_2:
        LD      HL,RAM_SOUND_MODULATOR_2

SOUND_3789:
        CALL    SOUND_COPY_BYTE
        BIT     2,A
        JR      Z,SOUND_3795
        LD      A,$FF
        LD      (RAM_SOUND_COUNTDOWN),A

SOUND_3795:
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

SOUND_CLEAR_PORTS:
        CALL    SOUND_DISABLE_MODULATORS
        LD      BC,$0818

SOUND_37B2:
        OUT     (C),A
        DJNZ    SOUND_37B2
        LD      (RAM_SOUND_PRIORITY),A
        RET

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
        DW      SOUND_SETUP_MODULATOR_1 ; command $09
        DW      SOUND_SETUP_MODULATOR_2 ; command $0A
        DW      SOUND_SET_AUX_COUNTDOWN ; command $0B
        DW      SOUND_YIELD ; command $0C
        DW      SOUND_END_STREAM ; command $0D
        DW      SOUND_JUMP_STREAM ; command $0E

; Remaining original bytes.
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
        JR      NC,SOUND_3813
        LD      (HL),$01

SOUND_3813:
        LD      A,(HL)
        BIT     0,C
        JR      Z,SOUND_381A
        NEG

SOUND_381A:
        INC     HL
        BIT     4,C
        JR      NZ,SOUND_384A
        ADD     A,(HL)
        LD      (HL),A
        LD      B,E
        CP      E
        JR      C,SOUND_382F
        LD      B,D
        CP      D
        JR      NC,SOUND_382F

SOUND_3829:
        INC     HL
        LD      C,(HL)
        OUT     (C),A
        POP     DE
        RET

SOUND_382F:
        BIT     1,C
        JR      Z,SOUND_383A
        LD      A,C
        XOR     $01
        EX      (SP),HL
        LD      (HL),A
        EX      (SP),HL
        LD      C,A

SOUND_383A:
        BIT     0,C
        LD      (HL),D
        JR      NZ,SOUND_3840
        LD      (HL),E

SOUND_3840:
        LD      A,B
        BIT     3,C
        JR      Z,SOUND_3848
        DEC     HL
        INC     (HL)
        INC     HL

SOUND_3848:
        JR      SOUND_3829

SOUND_384A:
        LD      A,D
        SUB     E
        LD      B,A
        LD      A,R

SOUND_384F:
        SUB     B
        JP      NC,SOUND_384F
        ADD     A,B
        ADD     A,E
        JR      SOUND_3829

SOUND_HOLD_COUNTDOWN:
        LD      A,$02
        LD      (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC     (HL)
        RET

;*******************************************************************************
; Byte preceding graphics data.
;*******************************************************************************

GRAPHICS_PREFIX:
        DB      $FF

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

;*******************************************************************************
; Four bytes preceding the graphics pointer table.
;*******************************************************************************

GRAPHICS_TABLE_FILL:
        DB      $FF,$FF,$FF,$FF

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW      PATTERN_3940
        DW      PATTERN_3950
        DW      PATTERN_3960
        DW      PATTERN_396E
        DW      PATTERN_397E
        DW      PATTERN_398E
        DW      PATTERN_399E
        DW      PATTERN_39AC
        DW      PATTERN_39BC
        DW      PATTERN_39DC
        DW      PATTERN_39FC
        DW      PATTERN_3A1C
        DW      PATTERN_3A3C
        DW      PATTERN_3A4E
        DW      PATTERN_3A5C
        DW      PATTERN_3A62
        DW      PATTERN_3A66
        DW      PATTERN_3A7E
        DW      PATTERN_3AB6
        DW      PATTERN_3AFE
        DW      PATTERN_3A6C
        DW      PATTERN_3A8C
        DW      PATTERN_3AC8
        DW      PATTERN_3B1E
        DW      PATTERN_3A72
        DW      PATTERN_3A9A
        DW      PATTERN_3ADA
        DW      PATTERN_3B3E
        DW      PATTERN_3A78
        DW      PATTERN_3AA8
        DW      PATTERN_3AEC
        DW      PATTERN_3B5E
        DW      PATTERN_3B7E
        DW      PATTERN_3B90
        DW      PATTERN_3BA0
        DW      PATTERN_3BB2
        DW      PATTERN_3BC4
        DW      PATTERN_3BC4
        DW      PATTERN_3BD2
        DW      PATTERN_3BD2
        DW      PATTERN_3BE0
        DW      PATTERN_3BE6
        DW      PATTERN_3BEC
        DW      PATTERN_3BE0
        DW      PATTERN_3BF6
        DW      PATTERN_3BF6
        DW      PATTERN_3C02
        DW      PATTERN_3C02
        DW      PATTERN_3C0E
        DW      PATTERN_3C1A
        DW      PATTERN_3C0E
        DW      PATTERN_3C1A
        DW      PATTERN_3C26
        DW      PATTERN_3C26
        DW      PATTERN_3C2A
        DW      PATTERN_3C2A
        DW      PATTERN_3C2E
        DW      PATTERN_3C2E
        DW      PATTERN_3C34
        DW      PATTERN_3C34
        DW      PATTERN_3C3A
        DW      PATTERN_3C3A
        DW      PATTERN_3C48
        DW      PATTERN_3C48
        DW      PATTERN_3C56
        DW      PATTERN_3C56
        DW      PATTERN_3C68
        DW      PATTERN_3C68
        DW      PATTERN_3C7A
        DW      PATTERN_3C80
        DW      PATTERN_3C8E
        DW      PATTERN_3C7A

;*******************************************************************************
; PATTERN_3940
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3940:
        DB      $02,$07 ; Width, height
        DB      $03,$00 ; . . . 3 . . . .
        DB      $03,$00 ; . . . 3 . . . .
        DB      $0F,$C0 ; . . 3 3 3 . . .
        DB      $0E,$C0 ; . . 3 2 3 . . .
        DB      $3E,$F0 ; . 3 3 2 3 3 . .
        DB      $38,$B0 ; . 3 2 . 2 3 . .
        DB      $30,$30 ; . 3 . . . 3 . .

;*******************************************************************************
; PATTERN_3950
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3950:
        DB      $02,$07 ; Width, height
        DB      $00,$3C ; . . . . . 3 3 .
        DB      $03,$FC ; . . . 3 3 3 3 .
        DB      $3F,$B0 ; . 3 3 3 2 3 . .
        DB      $FA,$F0 ; 3 3 2 2 3 3 . .
        DB      $EA,$C0 ; 3 2 2 2 3 . . .
        DB      $0B,$C0 ; . . 2 3 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3960
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3960:
        DB      $02,$06 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $FC,$00 ; 3 3 3 . . . . .
        DB      $2F,$C0 ; . 2 3 3 3 . . .
        DB      $0A,$FC ; . . 2 2 3 3 3 .
        DB      $2F,$C0 ; . 2 3 3 3 . . .
        DB      $FC,$00 ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_396E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_396E:
        DB      $02,$07 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $0B,$C0 ; . . 2 3 3 . . .
        DB      $EA,$C0 ; 3 2 2 2 3 . . .
        DB      $FA,$F0 ; 3 3 2 2 3 3 . .
        DB      $3F,$B0 ; . 3 3 3 2 3 . .
        DB      $03,$FC ; . . . 3 3 3 3 .
        DB      $00,$3C ; . . . . . 3 3 .

;*******************************************************************************
; PATTERN_397E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_397E:
        DB      $02,$07 ; Width, height
        DB      $30,$30 ; . 3 . . . 3 . .
        DB      $38,$B0 ; . 3 2 . 2 3 . .
        DB      $3E,$F0 ; . 3 3 2 3 3 . .
        DB      $0E,$C0 ; . . 3 2 3 . . .
        DB      $0F,$C0 ; . . 3 3 3 . . .
        DB      $03,$00 ; . . . 3 . . . .
        DB      $03,$00 ; . . . 3 . . . .

;*******************************************************************************
; PATTERN_398E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_398E:
        DB      $02,$07 ; Width, height
        DB      $00,$F0 ; . . . . 3 3 . .
        DB      $03,$E0 ; . . . 3 3 2 . .
        DB      $03,$AB ; . . . 3 2 2 2 3
        DB      $0F,$AF ; . . 3 3 2 2 3 3
        DB      $0E,$FC ; . . 3 2 3 3 3 .
        DB      $3F,$C0 ; . 3 3 3 3 . . .
        DB      $3C,$00 ; . 3 3 . . . . .

;*******************************************************************************
; PATTERN_399E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_399E:
        DB      $02,$06 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $00,$FC ; . . . . 3 3 3 .
        DB      $0F,$E0 ; . . 3 3 3 2 . .
        DB      $FE,$80 ; 3 3 3 2 2 . . .
        DB      $0F,$E0 ; . . 3 3 3 2 . .
        DB      $00,$FC ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_39AC
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_39AC:
        DB      $02,$07 ; Width, height
        DB      $F0,$00 ; 3 3 . . . . . .
        DB      $FF,$00 ; 3 3 3 3 . . . .
        DB      $3B,$F0 ; . 3 2 3 3 3 . .
        DB      $3E,$BC ; . 3 3 2 2 3 3 .
        DB      $0E,$AC ; . . 3 2 2 2 3 .
        DB      $0F,$80 ; . . 3 3 2 . . .
        DB      $03,$C0 ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_39BC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39BC:
        DB      $03,$0A     ; Width, height
        DB      $01,$54,$00 ; . . . 1 1 1 1 . . . . .
        DB      $06,$A9,$00 ; . . 1 2 2 2 2 1 . . . .
        DB      $10,$00,$40 ; . 1 . . . . . . 1 . . .
        DB      $60,$00,$90 ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90 ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90 ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90 ; 1 2 . . . . . . 2 1 . .
        DB      $10,$00,$40 ; . 1 . . . . . . 1 . . .
        DB      $06,$A9,$00 ; . . 1 2 2 2 2 1 . . . .
        DB      $01,$54,$00 ; . . . 1 1 1 1 . . . . .

;*******************************************************************************
; PATTERN_39DC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39DC:
        DB      $03,$0A     ; Width, height
        DB      $02,$A8,$00 ; . . . 2 2 2 2 . . . . .
        DB      $09,$56,$00 ; . . 2 1 1 1 1 2 . . . .
        DB      $25,$55,$80 ; . 2 1 1 1 1 1 1 2 . . .
        DB      $94,$01,$60 ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60 ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60 ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60 ; 2 1 1 . . . . 1 1 2 . .
        DB      $25,$55,$80 ; . 2 1 1 1 1 1 1 2 . . .
        DB      $09,$56,$00 ; . . 2 1 1 1 1 2 . . . .
        DB      $02,$A8,$00 ; . . . 2 2 2 2 . . . . .

;*******************************************************************************
; PATTERN_39FC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39FC:
        DB      $03,$0A     ; Width, height
        DB      $01,$54,$00 ; . . . 1 1 1 1 . . . . .
        DB      $06,$A9,$00 ; . . 1 2 2 2 2 1 . . . .
        DB      $1A,$AA,$40 ; . 1 2 2 2 2 2 2 1 . . .
        DB      $69,$56,$90 ; 1 2 2 1 1 1 1 2 2 1 . .
        DB      $69,$06,$90 ; 1 2 2 1 . . 1 2 2 1 . .
        DB      $69,$06,$90 ; 1 2 2 1 . . 1 2 2 1 . .
        DB      $69,$56,$90 ; 1 2 2 1 1 1 1 2 2 1 . .
        DB      $1A,$AA,$40 ; . 1 2 2 2 2 2 2 1 . . .
        DB      $06,$A9,$00 ; . . 1 2 2 2 2 1 . . . .
        DB      $01,$54,$00 ; . . . 1 1 1 1 . . . . .

;*******************************************************************************
; PATTERN_3A1C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3A1C:
        DB      $03,$0A     ; Width, height
        DB      $02,$A8,$00 ; . . . 2 2 2 2 . . . . .
        DB      $09,$56,$00 ; . . 2 1 1 1 1 2 . . . .
        DB      $25,$55,$80 ; . 2 1 1 1 1 1 1 2 . . .
        DB      $96,$A9,$60 ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $96,$59,$60 ; 2 1 1 2 1 1 2 1 1 2 . .
        DB      $96,$A9,$60 ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $96,$A9,$60 ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $25,$55,$80 ; . 2 1 1 1 1 1 1 2 . . .
        DB      $09,$56,$00 ; . . 2 1 1 1 1 2 . . . .
        DB      $02,$A8,$00 ; . . . 2 2 2 2 . . . . .

;*******************************************************************************
; PATTERN_3A3C
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3A3C:
        DB      $02,$08 ; Width, height
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $09,$60 ; . . 2 1 1 2 . .
        DB      $25,$98 ; . 2 1 1 2 1 2 .
        DB      $9A,$56 ; 2 1 2 2 1 1 1 2
        DB      $95,$A6 ; 2 1 1 1 2 2 1 2
        DB      $26,$58 ; . 2 1 2 1 1 2 .
        DB      $09,$60 ; . . 2 1 1 2 . .
        DB      $02,$80 ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3A4E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A4E:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $25,$80 ; . 2 1 1 2 . . .
        DB      $80,$60 ; 2 . . . 1 2 . .
        DB      $91,$20 ; 2 1 . 1 . 2 . .
        DB      $24,$80 ; . 2 1 . 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A5C
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A5C:
        DB      $01,$04 ; Width, height
        DB      $28     ; . 2 2 .
        DB      $92     ; 2 1 . 2
        DB      $86     ; 2 . 1 2
        DB      $28     ; . 2 2 .

;*******************************************************************************
; PATTERN_3A62
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3A62:
        DB      $01,$02 ; Width, height
        DB      $90     ; 2 1 . .
        DB      $60     ; 1 2 . .

;*******************************************************************************
; PATTERN_3A66
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A66:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $5A     ; 1 1 2 2
        DB      $59     ; 1 1 2 1
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_3A6C
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A6C:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $55     ; 1 1 1 1
        DB      $69     ; 1 2 2 1
        DB      $18     ; . 1 2 .

;*******************************************************************************
; PATTERN_3A72
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A72:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $65     ; 1 2 1 1
        DB      $A5     ; 2 2 1 1
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_3A78
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A78:
        DB      $01,$04 ; Width, height
        DB      $24     ; . 2 1 .
        DB      $69     ; 1 2 2 1
        DB      $55     ; 1 1 1 1
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_3A7E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A7E:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $AB,$E0 ; 2 2 2 3 3 2 . .
        DB      $9B,$A0 ; 2 1 2 3 2 2 . .
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A8C
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A8C:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $26,$80 ; . 2 1 2 2 . . .
        DB      $AA,$A0 ; 2 2 2 2 2 2 . .
        DB      $AF,$A0 ; 2 2 3 3 2 2 . .
        DB      $2B,$80 ; . 2 2 3 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A9A
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A9A:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $AE,$60 ; 2 2 3 2 1 2 . .
        DB      $BE,$A0 ; 2 3 3 2 2 2 . .
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3AA8
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AA8:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $2E,$80 ; . 2 3 2 2 . . .
        DB      $AF,$A0 ; 2 2 3 3 2 2 . .
        DB      $AA,$A0 ; 2 2 2 2 2 2 . .
        DB      $29,$80 ; . 2 2 1 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3AB6
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AB6:
        DB      $02,$08 ; Width, height
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $29,$A8 ; . 2 2 1 2 2 2 .
        DB      $A5,$BA ; 2 2 1 1 2 3 2 2
        DB      $A6,$BA ; 2 2 1 2 2 3 2 2
        DB      $2A,$F8 ; . 2 2 2 3 3 2 .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $02,$80 ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AC8
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AC8:
        DB      $02,$08 ; Width, height
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $29,$68 ; . 2 2 1 1 2 2 .
        DB      $AA,$5A ; 2 2 2 2 1 1 2 2
        DB      $AE,$AA ; 2 2 3 2 2 2 2 2
        DB      $2F,$E8 ; . 2 3 3 3 2 2 .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $02,$80 ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3ADA
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3ADA:
        DB      $02,$08 ; Width, height
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $2F,$A8 ; . 2 3 3 2 2 2 .
        DB      $AE,$9A ; 2 2 3 2 2 1 2 2
        DB      $AE,$5A ; 2 2 3 2 1 1 2 2
        DB      $2A,$68 ; . 2 2 2 1 2 2 .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $02,$80 ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AEC
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AEC:
        DB      $02,$08 ; Width, height
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $2B,$F8 ; . 2 2 3 3 3 2 .
        DB      $AA,$BA ; 2 2 2 2 2 3 2 2
        DB      $A5,$AA ; 2 2 1 1 2 2 2 2
        DB      $29,$68 ; . 2 2 1 1 2 2 .
        DB      $0A,$A0 ; . . 2 2 2 2 . .
        DB      $02,$80 ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AFE
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3AFE:
        DB      $03,$0A     ; Width, height
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $0F,$7F,$00 ; . . 3 3 1 3 3 3 . . . .
        DB      $3D,$FB,$C0 ; . 3 3 1 3 3 2 3 3 . . .
        DB      $F7,$EA,$B0 ; 3 3 1 3 3 2 2 2 2 3 . .
        DB      $F7,$FA,$F0 ; 3 3 1 3 3 3 2 2 3 3 . .
        DB      $3D,$7B,$C0 ; . 3 3 1 1 3 2 3 3 . . .
        DB      $0F,$FF,$00 ; . . 3 3 3 3 3 3 . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B1E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B1E:
        DB      $03,$0A     ; Width, height
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $0F,$5F,$00 ; . . 3 3 1 1 3 3 . . . .
        DB      $3D,$F7,$C0 ; . 3 3 1 3 3 1 3 3 . . .
        DB      $FD,$FD,$F0 ; 3 3 3 1 3 3 3 1 3 3 . .
        DB      $FF,$EF,$F0 ; 3 3 3 3 3 2 3 3 3 3 . .
        DB      $3E,$AB,$C0 ; . 3 3 2 2 2 2 3 3 . . .
        DB      $0F,$AF,$00 ; . . 3 3 2 2 3 3 . . . .
        DB      $03,$EC,$00 ; . . . 3 3 2 3 . . . . .
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B3E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B3E:
        DB      $03,$0A     ; Width, height
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $0F,$FF,$00 ; . . 3 3 3 3 3 3 . . . .
        DB      $3E,$D7,$C0 ; . 3 3 2 3 1 1 3 3 . . .
        DB      $FA,$FD,$F0 ; 3 3 2 2 3 3 3 1 3 3 . .
        DB      $EA,$BD,$F0 ; 3 2 2 2 2 3 3 1 3 3 . .
        DB      $3E,$F7,$C0 ; . 3 3 2 3 3 1 3 3 . . .
        DB      $0F,$DF,$00 ; . . 3 3 3 1 3 3 . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B5E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B5E:
        DB      $03,$0A     ; Width, height
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .
        DB      $03,$BC,$00 ; . . . 3 2 3 3 . . . . .
        DB      $0F,$AF,$00 ; . . 3 3 2 2 3 3 . . . .
        DB      $3E,$AB,$C0 ; . 3 3 2 2 2 2 3 3 . . .
        DB      $FF,$BF,$F0 ; 3 3 3 3 2 3 3 3 3 3 . .
        DB      $F7,$F7,$F0 ; 3 3 1 3 3 3 1 3 3 3 . .
        DB      $3D,$F7,$C0 ; . 3 3 1 3 3 1 3 3 . . .
        DB      $0F,$5F,$00 ; . . 3 3 1 1 3 3 . . . .
        DB      $03,$FC,$00 ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00 ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B7E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3B7E:
        DB      $02,$08 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $00,$00 ; . . . . . . . .
        DB      $01,$40 ; . . . 1 1 . . .
        DB      $06,$90 ; . . 1 2 2 1 . .
        DB      $06,$90 ; . . 1 2 2 1 . .
        DB      $01,$40 ; . . . 1 1 . . .
        DB      $00,$00 ; . . . . . . . .
        DB      $00,$00 ; . . . . . . . .

;*******************************************************************************
; PATTERN_3B90
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3B90:
        DB      $02,$07 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $2F,$F8 ; . 2 3 3 3 3 2 .
        DB      $2F,$F8 ; . 2 3 3 3 3 2 .
        DB      $2A,$A8 ; . 2 2 2 2 2 2 .
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $00,$00 ; . . . . . . . .

;*******************************************************************************
; PATTERN_3BA0
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BA0:
        DB      $02,$08 ; Width, height
        DB      $0F,$F0 ; . . 3 3 3 3 . .
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $F5,$5F ; 3 3 1 1 1 1 3 3
        DB      $F6,$9F ; 3 3 1 2 2 1 3 3
        DB      $F6,$9F ; 3 3 1 2 2 1 3 3
        DB      $F5,$5F ; 3 3 1 1 1 1 3 3
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $0F,$F0 ; . . 3 3 3 3 . .

;*******************************************************************************
; PATTERN_3BB2
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BB2:
        DB      $02,$08 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $05,$50 ; . . 1 1 1 1 . .
        DB      $15,$54 ; . 1 1 1 1 1 1 .
        DB      $14,$14 ; . 1 1 . . 1 1 .
        DB      $14,$14 ; . 1 1 . . 1 1 .
        DB      $15,$54 ; . 1 1 1 1 1 1 .
        DB      $05,$50 ; . . 1 1 1 1 . .
        DB      $00,$00 ; . . . . . . . .

;*******************************************************************************
; PATTERN_3BC4
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BC4:
        DB      $03,$04     ; Width, height
        DB      $00,$15,$03 ; . . . . . 1 1 1 . . . 3
        DB      $D7,$D7,$20 ; 3 1 1 3 3 1 1 3 . 2 . .
        DB      $D7,$D7,$0C ; 3 1 1 3 3 1 1 3 . . 3 .
        DB      $00,$15,$01 ; . . . . . 1 1 1 . . . 1

;*******************************************************************************
; PATTERN_3BD2
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD2:
        DB      $03,$04     ; Width, height
        DB      $00,$15,$02 ; . . . . . 1 1 1 . . . 2
        DB      $D7,$D7,$30 ; 3 1 1 3 3 1 1 3 . 3 . .
        DB      $D7,$D7,$08 ; 3 1 1 3 3 1 1 3 . . 2 .
        DB      $00,$15,$03 ; . . . . . 1 1 1 . . . 3

;*******************************************************************************
; PATTERN_3BE0
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3BE0:
        DB      $02,$02 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $66,$66 ; 1 2 1 2 1 2 1 2

;*******************************************************************************
; PATTERN_3BE6
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3BE6:
        DB      $02,$02 ; Width, height
        DB      $BB,$BA ; 2 3 2 3 2 3 2 2
        DB      $BB,$BA ; 2 3 2 3 2 3 2 2

;*******************************************************************************
; PATTERN_3BEC
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BEC:
        DB      $02,$04 ; Width, height
        DB      $77,$77 ; 1 3 1 3 1 3 1 3
        DB      $40,$01 ; 1 . . . . . . 1
        DB      $40,$01 ; 1 . . . . . . 1
        DB      $77,$77 ; 1 3 1 3 1 3 1 3

;*******************************************************************************
; PATTERN_3BF6
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3BF6:
        DB      $02,$05 ; Width, height
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $66,$40 ; 1 2 1 2 1 . . .
        DB      $DD,$C0 ; 3 1 3 1 3 . . .
        DB      $66,$40 ; 1 2 1 2 1 . . .
        DB      $1D,$00 ; . 1 3 1 . . . .

;*******************************************************************************
; PATTERN_3C02
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C02:
        DB      $02,$05 ; Width, height
        DB      $2E,$00 ; . 2 3 2 . . . .
        DB      $99,$80 ; 2 1 2 1 2 . . .
        DB      $EE,$C0 ; 3 2 3 2 3 . . .
        DB      $99,$80 ; 2 1 2 1 2 . . .
        DB      $2E,$00 ; . 2 3 2 . . . .

;*******************************************************************************
; PATTERN_3C0E
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C0E:
        DB      $02,$05 ; Width, height
        DB      $04,$00 ; . . 1 . . . . .
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $7D,$00 ; 1 3 3 1 . . . .
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $04,$00 ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3C1A
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C1A:
        DB      $02,$05 ; Width, height
        DB      $80,$80 ; 2 . . . 2 . . .
        DB      $22,$00 ; . 2 . 2 . . . .
        DB      $08,$00 ; . . 2 . . . . .
        DB      $22,$00 ; . 2 . 2 . . . .
        DB      $80,$80 ; 2 . . . 2 . . .

;*******************************************************************************
; PATTERN_3C26
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3C26:
        DB      $01,$02 ; Width, height
        DB      $D0     ; 3 1 . .
        DB      $70     ; 1 3 . .

;*******************************************************************************
; PATTERN_3C2A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3C2A:
        DB      $01,$02 ; Width, height
        DB      $70     ; 1 3 . .
        DB      $D0     ; 3 1 . .

;*******************************************************************************
; PATTERN_3C2E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C2E:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $BE     ; 2 3 3 2
        DB      $BE     ; 2 3 3 2
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_3C34
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C34:
        DB      $01,$04 ; Width, height
        DB      $28     ; . 2 2 .
        DB      $7D     ; 1 3 3 1
        DB      $7D     ; 1 3 3 1
        DB      $28     ; . 2 2 .

;*******************************************************************************
; PATTERN_3C3A
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C3A:
        DB      $02,$06 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $35,$C0 ; . 3 1 1 3 . . .
        DB      $EF,$B0 ; 3 2 3 3 2 3 . .
        DB      $EF,$B0 ; 3 2 3 3 2 3 . .
        DB      $35,$C0 ; . 3 1 1 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3C48
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C48:
        DB      $02,$06 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $3A,$C0 ; . 3 2 2 3 . . .
        DB      $DF,$70 ; 3 1 3 3 1 3 . .
        DB      $DF,$70 ; 3 1 3 3 1 3 . .
        DB      $3A,$C0 ; . 3 2 2 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3C56
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C56:
        DB      $02,$08 ; Width, height
        DB      $03,$C0 ; . . . 3 3 . . .
        DB      $0D,$70 ; . . 3 1 1 3 . .
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $EE,$7B ; 3 2 3 2 1 3 2 3
        DB      $ED,$BB ; 3 2 3 1 2 3 2 3
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $0D,$70 ; . . 3 1 1 3 . .
        DB      $03,$C0 ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_3C68
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C68:
        DB      $02,$08 ; Width, height
        DB      $03,$C0 ; . . . 3 3 . . .
        DB      $0E,$B0 ; . . 3 2 2 3 . .
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $DD,$B7 ; 3 1 3 1 2 3 1 3
        DB      $DE,$77 ; 3 1 3 2 1 3 1 3
        DB      $3F,$FC ; . 3 3 3 3 3 3 .
        DB      $0E,$B0 ; . . 3 2 2 3 . .
        DB      $03,$C0 ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_3C7A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C7A:
        DB      $01,$04 ; Width, height
        DB      $3C     ; . 3 3 .
        DB      $EB     ; 3 2 2 3
        DB      $EB     ; 3 2 2 3
        DB      $3C     ; . 3 3 .

;*******************************************************************************
; PATTERN_3C80
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C80:
        DB      $02,$06 ; Width, height
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $4F,$10 ; 1 . 3 3 . 1 . .
        DB      $70,$D0 ; 1 3 . . 3 1 . .
        DB      $70,$D0 ; 1 3 . . 3 1 . .
        DB      $4F,$10 ; 1 . 3 3 . 1 . .
        DB      $2A,$80 ; . 2 2 2 2 . . .

;*******************************************************************************
; PATTERN_3C8E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C8E:
        DB      $02,$08 ; Width, height
        DB      $15,$54 ; . 1 1 1 1 1 1 .
        DB      $8F,$F2 ; 2 . 3 3 3 3 . 2
        DB      $B2,$8E ; 2 3 . 2 2 . 3 2
        DB      $B4,$1E ; 2 3 1 . . 1 3 2
        DB      $B4,$1E ; 2 3 1 . . 1 3 2
        DB      $B2,$8E ; 2 3 . 2 2 . 3 2
        DB      $8F,$F2 ; 2 . 3 3 3 3 . 2
        DB      $15,$54 ; . 1 1 1 1 1 1 .

; ROM fill bytes ($3CA0–$3FFF).
ROM_FILL_3CA0:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
