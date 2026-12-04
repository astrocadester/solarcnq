;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE  CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3472
; Original   : solarcnqp.bin — SHA-1 99139da1e5b8a52251033de6902b537d3f9ab6bc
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
SND_MODULATOR_1                   EQU $08
SND_MODULATOR_2                   EQU $09
SND_AUX_COUNTDOWN                 EQU $0A
SND_YIELD                         EQU $0B
SND_END                           EQU $0C
SND_JUMP                          EQU $0D

        ORG     $2000

;*******************************************************************************
; Cartridge startup metadata and restart vectors
;*******************************************************************************

CART_HEADER:
        DB      $55,$18,$02,$8B,$20,$1C,$20

RST08_VECTOR:
        JP      $0000
RST10_VECTOR:
        JP      $0000
RST18_VECTOR:
        JP      $0000
RST20_VECTOR:
        JP      $0000
RST28_VECTOR:
        JP      $0000
RST30_VECTOR:
        JP      $0000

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
        DW      $2095

;*******************************************************************************
; Clear parameter RAM, obtain menu input and initialize player settings.
;*******************************************************************************

CONFIGURE_GAME_PARAMETERS:
        RST     $38
        DB      FILL+1,$00,$4F,$B0,$00,$00
        RST     $38
        DB      MENU+1,$8B,$20,$79,$20
        LD      A,$80
        JR      $202F
        LD      A,$40
        LD      ($4F33),A
        RST     $38
        DB      GETPAR+1,$6C,$20
        LD      BC,$4FF3
        LD      A,($4FF3)
        LD      B,A
        DEC     A
        CP      $04
        JR      NC,$2032
        LD      HL,$4F27
        LD      (HL),$07
        INC     HL
        DJNZ    $2045
        RST     $38
        DB      SETOUT+1,$B8,$00,$08
        DI      

;*******************************************************************************
; Interrupt initialization and game entry
;*******************************************************************************

INIT_INTERRUPTS:
        LD      A,$1A
        OUT     (INFBK),A
        LD      A,$20
        LD      I,A
        JP      NATIVE_2106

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
        DW      $207F
        DW      $205B
        DW      $2029
        DW      $2085
        DW      $2060
        DW      $2032
        DW      $0000
        DW      $2067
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
        CALL    NATIVE_20B6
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

NATIVE_20B6:
        LD      A,($4FFF)
        OR      $40
        NOP
        NOP
        LD      HL,$4E6B
        CALL    $2EA5
        CALL    NATIVE_2D5F
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_20E1
        LD      HL,$4EDE
        CALL    $2EA5
        LD      HL,$4EF0
        CALL    $2EA5
        LD      HL,$4F0D
        CALL    $2FAA
        JP      NATIVE_20F0

NATIVE_20E1:
        CALL    NATIVE_2B30
        LD      HL,$4ECD
        CALL    $2EA5
        LD      HL,$4F01
        CALL    $2EA5

NATIVE_20F0:
        CALL    NATIVE_2D50
        CALL    $3406
        LD      A,($4FFF)
        NOP
        NOP
        JP      $0200

;*******************************************************************************
; Two four-byte palette records.
;*******************************************************************************

GAME_PALETTES:
        DB      $63,$7D,$F4,$00,$63,$7D,$F4,$00

NATIVE_2106:
        SYSSUK  MCALL
        DW      $26BD

NATIVE_210A:
        EI
        CALL    NATIVE_2DFE
        SYSSUK  SENTRY
        DW      $212A
        SYSSUK  DOIT
        DW      GAME_DOIT_TABLE
        CALL    NATIVE_29F5
        CALL    $3403
        CALL    NATIVE_2846
        CALL    NATIVE_212E
        CALL    NATIVE_22C0
        CALL    NATIVE_2595
        JR      NATIVE_210A

;*******************************************************************************
; Four zero bytes.
;*******************************************************************************

EVENT_LOOP_PADDING:
        DB      $00,$00,$00,$00

NATIVE_212E:
        CALL    NATIVE_221A
        LD      B,A
        BIT     7,B
        RET     Z
        LD      C,(IX+$07)
        BIT     7,C
        RET     NZ
        BIT     6,B
        JP      NZ,NATIVE_21B8
        BIT     5,B
        JP      NZ,NATIVE_21D2
        BIT     3,C
        JP      NZ,NATIVE_21D2
        LD      C,$00
        LD      HL,($4EC9)
        CALL    NATIVE_2507
        PUSH    HL
        LD      A,B
        AND     $0F
        SYSSUK  INDEXW
        DW      $222A
        AND     $03
        SYSSUK  INDEXB
        DW      $2242
        POP     HL
        ADD     HL,DE
        CP      H
        JR      C,NATIVE_21C9
        CP      (IX+$03)
        JR      Z,NATIVE_216B
        INC     C

NATIVE_216B:
        LD      ($4EC9),HL
        LD      HL,($4ECB)
        CALL    NATIVE_250E
        PUSH    HL
        LD      A,B
        AND     $03
        BIT     4,B
        JR      Z,NATIVE_217E
        OR      $04

NATIVE_217E:
        SYSSUK  INDEXW
        DW      $2232
        AND     $03
        SYSSUK  INDEXB
        DW      TRACKER_DIRECTION_INDEX
        POP     HL
        ADD     HL,DE
        CP      H
        JR      C,NATIVE_21C9
        LD      A,H
        CP      $09
        JR      C,NATIVE_21C9
        CP      (IX+$05)
        JR      Z,NATIVE_2198
        INC     C

NATIVE_2198:
        LD      ($4ECB),HL
        DEC     C
        RET     M

NATIVE_219D:
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      A,B
        AND     $03
        LD      BC,$0007
        BIT     6,(IX+$00)
        LD      HL,$3720
        JR      Z,NATIVE_21B5
        LD      HL,$3728

NATIVE_21B5:
        JP      $24CF

NATIVE_21B8:
        RES     3,(IX+$07)
        LD      (IX+$06),$03
        INC     (IX+$00)
        BIT     2,(IX+$00)
        JR      Z,NATIVE_219D

NATIVE_21C9:
        LD      (IX+$00),$00
        SET     7,(IX+$07)
        RET

NATIVE_21D2:
        LD      A,B
        AND     $03
        LD      B,A
        PUSH    BC
        CALL    NATIVE_21FD
        CALL    NATIVE_2E75
        CALL    NATIVE_220F
        CALL    NATIVE_2B19
        POP     BC
        LD      A,B
        SYSSUK  INDEXB
        DW      $224E
        LD      C,A
        INC     B
        XOR     A
        SCF

NATIVE_21ED:
        RLA
        DJNZ    NATIVE_21ED
        OR      (IX+$01)
        LD      (IX+$01),A
        LD      (IX+$00),$C0
        JP      NATIVE_2BD3

NATIVE_21FD:
        CALL    NATIVE_221A
        AND     $03
        SYSSUK  INDEXW
        DW      $2246

NATIVE_2206:
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET

NATIVE_220F:
        CALL    NATIVE_221A
        AND     $03
        SYSSUK  INDEXW
        DW      $2222
        JR      NATIVE_2206

NATIVE_221A:
        LD      IX,$4EC7
        LD      A,(IX+$00)
        RET

;*******************************************************************************
; Indexed direction values.
;*******************************************************************************

OBJECT_DIRECTION_WORDS:
        DW      $090F
        DW      $0913
        DW      $0917
        DW      $0919

;*******************************************************************************
; Eight zero bytes in the direction lookup region.
;*******************************************************************************

OBJECT_DIRECTION_ZEROES:
        DB      $00,$00,$00,$00,$00,$00,$00,$00

;*******************************************************************************
; Indexed masks and direction values.
;*******************************************************************************
OBJECT_DIRECTION_VALUES:
        DB      $00,$01,$80,$00,$40,$00,$20,$00
        DB      $00,$FF,$80,$FF,$C0,$FF,$E0,$FF
        DB      $9C,$98,$94,$90,$08,$05,$0C,$09
        DB      $10,$0D,$14,$11,$04,$03,$02,$01

NATIVE_2252:
        LD      HL,$4F11
        SET     0,(HL)
        LD      IX,$4EC7
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_23D9
        LD      A,(IX+$01)
        CP      $0F
        JP      NC,NATIVE_23D9
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     1,(HL)
        LD      E,A

NATIVE_2270:
        RST     $38
        DB      RANGED+1,$00
        AND     $03
        LD      D,A
        INC     A
        LD      B,A
        XOR     A
        SCF

NATIVE_227A:
        RLA
        DJNZ    NATIVE_227A
        AND     E
        JR      NZ,NATIVE_2270
        LD      A,($4E69)
        CP      $2E
        LD      A,$09
        JR      NC,NATIVE_2290
        LD      A,D
        SYSSUK  INDEXB
        DW      TRACKER_DIRECTION_INDEX
        SET     4,D

NATIVE_2290:
        LD      (IX+$05),A
        RST     $38
        DB      RANGED+1,$8C
        LD      (IX+$03),A
        CALL    $22B4
        LD      B,C
        LD      A,($4E65)
        CALL    $22B4
        LD      A,C
        CP      B
        LD      A,$80
        JR      Z,NATIVE_22AF
        SET     3,A
        JR      C,NATIVE_22AF
        XOR     $0C

NATIVE_22AF:
        OR      D
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Repeated subtraction by 50.
;*******************************************************************************

DIVIDE_BY_50:
        LD      C,$FF

NATIVE_22B6:
        INC     C
        SUB     $32
        JR      NC,NATIVE_22B6
        RET
TRACKER_DIRECTION_INDEX:
        DB      $58,$54,$50,$4C

NATIVE_22C0:
        LD      IX,$4EEA
        LD      C,(IX+$07)
        BIT     7,C
        RET     NZ
        LD      B,(IX+$00)
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_2380
        BIT     5,B
        JP      NZ,NATIVE_239B
        BIT     3,C
        JP      NZ,NATIVE_239B
        LD      C,$00
        LD      IY,$4E60
        EXX
        LD      A,(IY+$05)
        SUB     (IX+$03)
        JR      NC,NATIVE_22F0
        NEG

NATIVE_22F0:
        LD      D,A
        LD      A,(IY+$09)
        SUB     (IX+$05)
        JR      NC,NATIVE_22FB
        NEG

NATIVE_22FB:
        LD      H,A
        LD      L,$40
        LD      E,L

NATIVE_22FF:
        SRL     H
        JR      Z,NATIVE_230F
        SRL     D
        JR      NZ,NATIVE_22FF

NATIVE_2307:
        SRL     L
        SRL     H
        JR      NZ,NATIVE_2307
        JR      NATIVE_2315

NATIVE_230F:
        SRL     E
        SRL     D
        JR      NZ,NATIVE_230F

NATIVE_2315:
        PUSH    HL
        EXX
        POP     DE
        LD      HL,($4EEC)
        LD      A,(IY+$05)
        SUB     H
        CALL    C,NATIVE_23BD
        ADD     A,$04
        CP      $08
        JR      C,NATIVE_2337
        ADD     HL,DE
        LD      A,H
        CP      $A0
        JR      NC,NATIVE_2392
        CP      (IX+$03)
        JR      Z,NATIVE_2334
        INC     C

NATIVE_2334:
        LD      ($4EEC),HL

NATIVE_2337:
        EXX
        PUSH    DE
        EXX
        POP     DE
        LD      HL,($4EEE)
        LD      A,(IY+$09)
        SUB     H
        CALL    C,NATIVE_23BD
        ADD     A,$02
        CP      $04
        JR      C,NATIVE_235E
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,NATIVE_2392
        CP      $57
        JR      NC,NATIVE_2392
        CP      (IX+$05)
        JR      Z,NATIVE_235B
        INC     C

NATIVE_235B:
        LD      ($4EEE),HL

NATIVE_235E:
        DEC     C
        RET     M
        CALL    NATIVE_290B

NATIVE_2363:
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$03)
        LD      D,(IX+$05)
        LD      BC,$0007
        BIT     6,(IX+$00)
        LD      HL,$3740
        JR      Z,NATIVE_237D
        LD      HL,$3748

NATIVE_237D:
        JP      $24CF

NATIVE_2380:
        RES     3,(IX+$07)
        LD      (IX+$06),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,NATIVE_2363

NATIVE_2392:
        LD      (IX+$00),$00
        SET     7,(IX+$07)
        RET

NATIVE_239B:
        INC     (IX+$01)
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     4,(HL)
        CALL    NATIVE_2919
        CALL    NATIVE_23C5
        CALL    NATIVE_2E75
        LD      DE,$0910
        CALL    NATIVE_23C8
        CALL    NATIVE_2B19
        LD      BC,$0006
        CALL    NATIVE_2BD3
        JR      NATIVE_2363

NATIVE_23BD:
        LD      A,D
        CPL
        LD      D,A
        LD      A,E
        CPL
        LD      E,A
        INC     DE
        RET

NATIVE_23C5:
        LD      DE,$0709

NATIVE_23C8:
        LD      IX,$4EEA
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$05)
        RET

;*******************************************************************************
; Clear cached object state.
;*******************************************************************************

CLEAR_OBJECT_STATE:
        XOR     A
        LD      ($4F11),A

NATIVE_23D9:
        LD      A,($4F11)
        CP      $0F
        RET     Z
        LD      A,($4F12)
        BIT     5,A
        JR      Z,NATIVE_2406
        LD      A,($4EEB)
        CP      $04
        JR      C,NATIVE_2406
        LD      A,($4EC8)
        CP      $0F
        JR      NZ,NATIVE_2406
        LD      A,($4EFD)
        CP      $04
        JR      C,NATIVE_2406
        LD      HL,$4F12
        SET     4,(HL)
        LD      A,$02
        LD      ($4FD9),A
        RET

NATIVE_2406:
        RST     $38
        DB      RANGED+1,$00
        AND     $03
        INC     A
        LD      ($4FD6),A
        LD      A,($4E60)
        AND     $B0
        CP      $80
        RET     NZ
        RST     $38
        DB      RANGED+1,$00
        AND     $03

;*******************************************************************************
; Select a native address using BIOS INDEXW.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        SYSSUK  INDEXW
        DW      OBJECT_DISPATCH_TABLE
        EX      DE,HL
        JP      (HL)

;*******************************************************************************
; Four indexed native destinations.
;*******************************************************************************

OBJECT_DISPATCH_TABLE:
        DW      $255B
        DW      $242A
        DW      $281A
        DW      $2252

NATIVE_242A:
        LD      HL,$4F11
        SET     1,(HL)
        LD      IX,$4EEA
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_23D9
        LD      A,(IX+$01)
        CP      $04
        JP      NC,NATIVE_23D9
        CALL    NATIVE_2C82
        AND     $0F
        SYSSUK  INDEXW
        DW      $2461
        RST     $38
        DB      RANGED+1,$00
        AND     E
        ADD     A,D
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
        DW      UPDATE_RANDOMIZED_DISPLAY
        DB      $50             ; Semaphore 7 changed
        DW      DISPLAY_SCORE_VALUE
        DB      $51             ; Seconds timer expired
        DW      SERVICE_ALL_COUNTERS
        DB      $41             ; Counter 0 expired
        DW      SET_GAME_STATE_FLAGS
        DB      $06             ; Counter 5 expired (jump)
        DW      NATIVE_2106
        DB      $42             ; Counter 1 expired
        DW      CLEAR_OBJECT_STATE
        DB      $43             ; Counter 2 expired
        DW      NATIVE_2935
        DB      $45             ; Counter 4 expired
        DW      ADVANCE_GAME_STATE
        DB      $44             ; Counter 3 expired
        DW      CALCULATE_RELATIVE_OBJECT
        DB      ENDx

;*******************************************************************************
; Decrement all BIOS counters.
;*******************************************************************************

SERVICE_ALL_COUNTERS:
        RST     $38
        DB      DECCTS+1,$FF
        RET

;*******************************************************************************
; Select direction and update player object flags.
;*******************************************************************************

SELECT_PLAYER_DIRECTION:
PLAYER_1_JOYSTICK:
        LD      E,$01
        JR      $24AF
PLAYER_2_JOYSTICK:
        LD      E,$02
        JR      $24AF
PLAYER_3_JOYSTICK:
        LD      E,$03
        JR      $24AF
PLAYER_4_JOYSTICK:
        LD      E,$04
        LD      A,($4F26)
        CP      E
        RET     NZ
        LD      HL,$4E61
        LD      A,(HL)
        AND     $F0
        OR      B
        LD      (HL),A
        RET     

;*******************************************************************************
; Set game flags and advance state.
;*******************************************************************************

SET_GAME_STATE_FLAGS:
        LD      HL,$4F13
        SET     1,(HL)
        RET     

ADVANCE_GAME_STATE:
        LD      HL,$4F33
        SET     5,(HL)
        LD      HL,$4F24
        INC     (HL)
        JP      NATIVE_2106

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
        JR      NZ,NATIVE_24DE
        LD      C,$05
        ADD     HL,BC

NATIVE_24DE:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    NATIVE_24F8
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

NATIVE_24F8:
        LD      A,E
        AND     $03
        OR      $20
        INC     HL
        LD      (HL),A
        CALL    NATIVE_2B94
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        RET

NATIVE_2507:
        LD      A,H
        EXX
        LD      HL,$2542
        JR      NATIVE_2520

NATIVE_250E:
        LD      A,H
        EXX
        LD      HL,$2555
        SUB     $2E
        JR      C,NATIVE_251E
        CALL    NATIVE_2525
        AND     A
        SBC     HL,DE
        RET

NATIVE_251E:
        NEG

NATIVE_2520:
        CALL    NATIVE_2525
        ADD     HL,DE
        RET

NATIVE_2525:
        RRCA
        RRCA
        RRCA
        AND     $1F
        RST     $38
        DB      $5C
        LD      E,A
        LD      D,$00
        PUSH    DE
        CALL    NATIVE_2C82
        POP     DE
        AND     $0F
        INC     A
        LD      HL,$0000

NATIVE_253A:
        ADD     HL,DE
        DEC     A
        JR      NZ,NATIVE_253A
        PUSH    HL
        EXX
        POP     DE
        RET

;*******************************************************************************
; Indexed scale and movement values.
;*******************************************************************************

OBJECT_SCALE_VALUES:
        DB      $03,$03,$03,$03,$04,$04,$04,$04
        DB      $05,$05,$06,$07,$08,$09,$0A,$0C
        DB      $10,$15,$20,$00,$02,$02,$02,$02
        DB      $02

NATIVE_255B:
        LD      HL,$4F11
        SET     2,(HL)
        LD      IX,$4EFC
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_23D9
        LD      A,(IX+$01)
        CP      $04
        JP      NC,NATIVE_23D9
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     4,(HL)
        RST     $38
        DB      RANGED+1,$00
        AND     $3F
        ADD     A,$0C
        LD      B,A
        SUB     $58
        CP      $08
        LD      A,B
        JR      NC,NATIVE_2589
        ADD     A,$08

NATIVE_2589:
        LD      (IX+$04),A
        LD      (IX+$03),$93
        LD      (IX+$00),$80
        RET

NATIVE_2595:
        CALL    NATIVE_26A1
        LD      B,A
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_2646
        BIT     5,B
        JP      NZ,NATIVE_2661
        BIT     3,C
        JP      NZ,NATIVE_2661
        AND     $0C
        LD      D,A
        LD      A,(IX+$04)
        CP      $2E
        JR      C,NATIVE_25BF
        SUB     $5C
        NEG

NATIVE_25BF:
        SUB     $12
        LD      E,$77
        JR      C,NATIVE_25D3
        SUB     $06
        LD      E,$57
        JR      C,NATIVE_25D3
        SUB     $06
        LD      E,$37
        JR      C,NATIVE_25D3
        LD      E,$17

NATIVE_25D3:
        LD      A,(IX+$03)
        CP      E
        JR      NC,NATIVE_25DB
        SET     4,B

NATIVE_25DB:
        BIT     4,B
        JR      NZ,NATIVE_25F3
        LD      D,$0C
        CP      $38
        JR      C,NATIVE_25F3
        LD      D,$08
        CP      $58
        JR      C,NATIVE_25F3
        LD      D,$04
        CP      $78
        JR      C,NATIVE_25F3
        LD      D,$00

NATIVE_25F3:
        LD      A,B
        AND     $F3
        OR      D
        LD      (IX+$00),A
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXB
        DW      $26B9
        BIT     4,B
        JR      Z,NATIVE_2608
        NEG

NATIVE_2608:
        LD      E,A
        RLA
        LD      D,$00
        JR      NC,NATIVE_260F
        DEC     D

NATIVE_260F:
        LD      HL,($4EFE)
        ADD     HL,DE
        LD      A,H
        BIT     4,B
        LD      D,$94
        JR      Z,NATIVE_261C
        LD      D,$90

NATIVE_261C:
        CP      D
        JR      NC,NATIVE_2658
        CP      (IX+$03)
        LD      ($4EFE),HL
        RET     Z
        CALL    NATIVE_290B

NATIVE_2629:
        LD      A,(IX+$00)
        AND     $0F
        LD      E,(IX+$03)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3750
        JR      Z,NATIVE_2643
        LD      HL,$3770

NATIVE_2643:
        JP      $24CF

NATIVE_2646:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,NATIVE_2629

NATIVE_2658:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

NATIVE_2661:
        INC     (IX+$01)
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     4,(HL)
        CALL    NATIVE_2919
        CALL    NATIVE_2680
        CALL    NATIVE_2E75
        CALL    NATIVE_2694
        CALL    NATIVE_2B19
        LD      BC,$0007
        CALL    NATIVE_2BD3
        JR      NATIVE_2629

NATIVE_2680:
        CALL    NATIVE_26A1
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXW
        DW      $26B1

NATIVE_268B:
        LD      H,D
        LD      L,E
        LD      C,(IX+$03)
        LD      B,(IX+$04)
        RET

NATIVE_2694:
        CALL    NATIVE_26A1
        RRA
        RRA
        AND     $03
        SYSSUK  INDEXW
        DW      $26A9
        JR      NATIVE_268B

NATIVE_26A1:
        LD      IX,$4EFC
        LD      A,(IX+$00)
        RET

;*******************************************************************************
; Indexed direction and coordinate values.
;*******************************************************************************
TRACKING_DIRECTION_VALUES:
        DB      $0D,$09,$0F,$09,$11,$09,$13,$09
        DB      $06,$03,$08,$05,$0A,$07,$0C,$09
        DB      $F8,$F0,$E8,$E0

;*******************************************************************************
; Original BIOS macro commands and inline operands.
;*******************************************************************************
PLAYER_DISPLAY_UPI:
        DB      COLSET+1,$FE,$20
        DB      RCALL+1,$66,$27
        DB      RCALL+1,$16,$27
        DB      RCALL+1,$99,$27
        DB      STRDIS+1,$23,$00,$4C,$F8,$27
        DB      RCALL+1,$BD,$27
        DB      STRDIS+1,$0A,$36,$54,$EB,$27
        DB      RCALL+1,$A9,$2B
        DB      SETB+1,$01,$42,$4F
        DB      RCALL+1,$CA,$27
        DB      RCALL+1,$66,$27
        DB      STRDIS+1,$1E,$0C,$D4,$F5,$27
        DB      RCALL+1,$A9,$2B
        DB      SETB+1,$01,$41,$4F
        DB      RCALL+1,$CE,$27
        DB      RCALL+1,$66,$27
        DB      SETB+1,$80,$DE,$4F
        DB      DISNUM+1,$40,$00,$04,$01,$26,$4F
        DB      SETB+1,$08,$13,$4F
        DB      RCALL+1,$B9,$29
        DB      RCALL+1,$83,$29
        DB      SETB+1,$01,$D6,$4F
        DB      SETB+1,$01,$D8,$4F
        DB      MRET

;*******************************************************************************
; Update player flags and display values.
;*******************************************************************************
UPDATE_PLAYER_DISPLAY:
        LD      HL,$4F33
        BIT     5,(HL)
        RET     Z
        LD      HL,$4F24
        LD      A,(HL)
        CP      $05
        JR      NZ,$2726
        LD      (HL),$00
        LD      HL,RAM_SOUND_EVENTS_LOW
        SET     5,(HL)
        CP      $05
        JR      NZ,$273F
        RST     $38
        DB      STRDIS+1,$20,$48,$04,$0D,$28
        EX      AF,AF'
        LD      HL,$4F26
        CALL    $2BFB
        INC     (HL)
        EX      AF,AF'
        RST     $38
        DB      INDEXW+1,$6F,$27
        EX      DE,HL
        LD      C,$4C
        LD      DE,$281C
        SYSTEM  STRDIS
        RST     $38
        DB      INDEXW+1,$79,$27
        LD      B,D
        LD      C,E
        CALL    $2BD3
        RST     $38
        DB      STRDIS+1,$04,$00,$88,$02,$28
        RST     $38
        DB      STRDIS+1,$4C,$28,$4C,$08,$28
        RST     $38
        DB      RCALL+1,$D2,$27
        DI      
        RST     $38
        DB      FILL+1,$00,$40,$14,$0F,$00
        JP      $3400

;*******************************************************************************
; Bonus display pointers and values.
;*******************************************************************************
BONUS_LOOKUP_WORDS:
        DB      $85,$27,$89,$27,$8D,$27,$91,$27
        DB      $95,$27,$50,$00,$00,$01,$00,$02
        DB      $00,$03,$00,$05

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2785:
        DB      " 50",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2789:
        DB      "100",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_278D:
        DB      "200",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2791:
        DB      "300",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2795:
        DB      "500",0

;*******************************************************************************
; Update selected player and wait for input.
;*******************************************************************************
PLAYER_DISPLAY_HELPERS:
        LD      HL,$4F33
        BIT     5,(HL)
        RES     5,(HL)
        RET     NZ
        LD      B,$04
        LD      A,($4FF3)
        INC     A
        LD      C,A
        LD      HL,$4F26
        LD      A,(HL)
        INC     A
        CP      C
        JR      C,$27B2
        LD      A,$01
        LD      (HL),A
        CALL    $2BFB
        LD      A,(HL)
        AND     A
        RET     NZ
        DJNZ    $27A3
        SYSTEM  QUIT
        LD      C,$48
        LD      DE,$1948
        LD      A,($4F26)
        OR      $30
        SYSTEM  CHRDIS
        RET     
        LD      D,$60
        JR      $27D4
        LD      D,$34
        JR      $27D4
        LD      D,$40
        RST     $38
        DB      PAWS+1,$02
        PUSH    DE
        CALL    $3403
        POP     DE
        LD      A,($4F26)
        ADD     A,$0F
        LD      C,A
        IN      A,(C)
        BIT     4,A
        RET     NZ
        DEC     D
        JR      NZ,$27D4
        RET     

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_27EB:
        DB      "GET READY",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_27F5:
        DB      "GO",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_27F8:
        DB      "PLAYER",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_27FF:
        DB      "UP",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2802:
        DB      "BONUS",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_2808:
        DB      " PTS",0

;*******************************************************************************
; Display text.
;*******************************************************************************
TEXT_280D:
        DB      "EXTRA PLAYER",0

NATIVE_281A:
        LD      HL,$4F11
        SET     3,(HL)
        LD      IX,$4ED9
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_23D9
        LD      A,($4F12)
        BIT     5,A
        JP      NZ,NATIVE_23D9
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     2,(HL)
        LD      (IX+$04),$2E
        LD      (IX+$02),$8C
        LD      (IX+$00),$80
        JP      NATIVE_2935

NATIVE_2846:
        LD      IX,$4ED9
        LD      C,(IX+$06)
        BIT     7,C
        RET     NZ
        LD      B,(IX+$00)
        BIT     7,B
        RET     Z
        BIT     6,B
        JP      NZ,NATIVE_28CE
        BIT     5,B
        JP      NZ,NATIVE_28E9
        BIT     3,C
        JP      NZ,NATIVE_28E9
        LD      C,$00
        LD      HL,($4EDA)
        CALL    NATIVE_2507
        LD      DE,$FF40
        ADD     HL,DE
        LD      A,H
        CP      $A0
        JR      NC,NATIVE_28E0
        CP      (IX+$02)
        JR      Z,NATIVE_287C
        INC     C

NATIVE_287C:
        LD      ($4EDA),HL
        LD      HL,($4EDC)
        CALL    NATIVE_250E
        LD      A,(IX+$00)
        AND     $0C
        LD      DE,$0000
        JR      Z,NATIVE_2899
        LD      DE,$FFC0
        SUB     $04
        JR      Z,NATIVE_2899
        LD      DE,$0040

NATIVE_2899:
        ADD     HL,DE
        LD      A,H
        CP      $08
        JR      C,NATIVE_28E0
        CP      $58
        JR      NC,NATIVE_28E0
        CP      (IX+$04)
        JR      Z,NATIVE_28A9
        INC     C

NATIVE_28A9:
        LD      ($4EDC),HL
        DEC     C
        RET     M
        CALL    NATIVE_290B

NATIVE_28B1:
        LD      A,(IX+$00)
        AND     $03
        LD      E,(IX+$02)
        LD      D,(IX+$04)
        LD      BC,$0006
        BIT     6,(IX+$00)
        LD      HL,$3730
        JR      Z,NATIVE_28CB
        LD      HL,$3738

NATIVE_28CB:
        JP      $24CF

NATIVE_28CE:
        RES     3,(IX+$06)
        LD      (IX+$05),$04
        INC     (IX+$00)
        LD      A,(IX+$00)
        AND     $03
        JR      NZ,NATIVE_28B1

NATIVE_28E0:
        LD      (IX+$00),$00
        SET     7,(IX+$06)
        RET

NATIVE_28E9:
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     3,(HL)
        CALL    NATIVE_2919
        CALL    NATIVE_2924
        CALL    NATIVE_2E75
        LD      HL,$0913
        LD      DE,$090F
        CALL    NATIVE_292A
        CALL    NATIVE_2B19
        LD      BC,$0005
        CALL    NATIVE_2BD3
        JR      NATIVE_28B1

NATIVE_290B:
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

NATIVE_2919:
        LD      A,(IX+$00)
        AND     $F0
        OR      $40
        LD      (IX+$00),A
        RET

NATIVE_2924:
        LD      HL,$090C
        LD      DE,$0508

NATIVE_292A:
        LD      IX,$4ED9
        LD      C,(IX+$02)
        LD      B,(IX+$04)
        RET

NATIVE_2935:
        LD      IY,$4E60
        LD      A,(IY+$00)
        AND     $90
        CP      $80
        RET     NZ
        LD      IX,$4ED9
        BIT     7,(IX+$00)
        RET     Z
        LD      HL,$4F12
        BIT     5,(HL)
        RET     NZ
        RST     $38
        DB      RANGED+1,$00
        AND     $01
        INC     A
        LD      ($4FD7),A
        LD      C,$00
        LD      A,(IY+$05)
        CP      (IX+$02)
        JR      NC,NATIVE_2979
        LD      A,(IY+$09)
        SUB     (IX+$04)
        PUSH    AF
        POP     DE
        ADD     A,$03
        CP      $06
        JR      C,NATIVE_2979
        BIT     7,E
        LD      C,$04
        JR      NZ,NATIVE_2979
        LD      C,$08

NATIVE_2979:
        LD      A,(IX+$00)
        AND     $F3
        OR      C
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Draw indexed player-count display.
;*******************************************************************************

DISPLAY_PLAYER_COUNT:
        LD      HL,$4F26
        CALL    $2BFB
        LD      A,(HL)
        DEC     A
        RET     Z
        CP      $0D
        JR      C,NATIVE_2992
        LD      A,$0C

NATIVE_2992:
        LD      B,A
        DI      
        LD      A,$20
        OUT     (MAGIC),A
        LD      HL,$29AD

NATIVE_299B:
        LD      E,(HL)
        INC     HL
        LD      D,$00
        PUSH    HL
        EX      DE,HL
        PUSH    BC
        LD      DE,$3778
        CALL    $2EE6
        POP     BC
        POP     HL
        DJNZ    NATIVE_299B
        RET     

;*******************************************************************************
; Twelve display row offsets.
;*******************************************************************************
DISPLAY_ROW_OFFSETS:
        DB      $04,$06,$08,$0A,$0C,$0E,$18,$1A
        DB      $1C,$1E,$20,$22

;*******************************************************************************
; Initialize indexed player record.
;*******************************************************************************

INITIALIZE_PLAYER_RECORD:
        LD      IX,$4E60
        LD      (IX+$00),$E0
        LD      (IX+$03),$01
        LD      (IX+$05),$04
        LD      (IX+$07),$01
        LD      (IX+$09),$0F
        LD      (IX+$0A),$02
        RET     

NATIVE_29D6:
        LD      (IX+$0B),$08
        DEC     (IX+$0A)
        JP      P,NATIVE_2AA9
        LD      (IX+$00),$00
        SET     7,(IX+$0C)
        LD      A,$02
        LD      ($4FDA),A
        LD      HL,$4F26
        CALL    NATIVE_2BFB
        DEC     (HL)
        RET

NATIVE_29F5:
        LD      IX,$4E60
        BIT     7,(IX+$0C)
        RET     NZ
        BIT     7,(IX+$00)
        RET     Z
        BIT     4,(IX+$00)
        JR      NZ,NATIVE_29D6
        BIT     3,(IX+$0C)
        CALL    NZ,NATIVE_2AE7
        BIT     5,(IX+$00)
        CALL    NZ,NATIVE_2ACD
        LD      A,(IX+$01)
        AND     $0F
        LD      B,A
        LD      C,$00
        LD      HL,($4E64)
        LD      A,H
        CP      $08
        JR      C,NATIVE_2A2E
        BIT     5,(IX+$00)
        CALL    Z,NATIVE_2507

NATIVE_2A2E:
        LD      DE,($4E62)
        BIT     2,B
        JR      Z,NATIVE_2A3E
        SBC     HL,DE
        JR      NC,NATIVE_2A4C
        RES     2,B
        JR      NATIVE_2A56

NATIVE_2A3E:
        BIT     3,B
        JR      Z,NATIVE_2A43
        ADD     HL,DE

NATIVE_2A43:
        LD      A,H
        CP      $98
        JR      C,NATIVE_2A4C
        RES     3,B
        JR      NATIVE_2A56

NATIVE_2A4C:
        LD      A,H
        CP      (IX+$05)
        JR      Z,NATIVE_2A53
        INC     C

NATIVE_2A53:
        LD      ($4E64),HL

NATIVE_2A56:
        LD      HL,($4E68)
        LD      A,(IX+$05)
        CP      $08
        JR      C,NATIVE_2A67
        BIT     5,(IX+$00)
        CALL    Z,NATIVE_250E

NATIVE_2A67:
        LD      DE,($4E66)
        BIT     0,B
        JR      Z,NATIVE_2A7A
        SBC     HL,DE
        LD      A,H
        CP      $08
        JR      NC,NATIVE_2A88
        RES     0,B
        JR      NATIVE_2A92

NATIVE_2A7A:
        BIT     1,B
        JR      Z,NATIVE_2A88
        ADD     HL,DE
        LD      A,H
        CP      $55
        JR      C,NATIVE_2A88
        RES     1,B
        JR      NATIVE_2A92

NATIVE_2A88:
        LD      A,H
        CP      (IX+$09)
        JR      Z,NATIVE_2A8F
        INC     C

NATIVE_2A8F:
        LD      ($4E68),HL

NATIVE_2A92:
        BIT     6,(IX+$00)
        RES     6,(IX+$00)
        JR      NZ,NATIVE_2A9E
        DEC     C
        RET     M

NATIVE_2A9E:
        LD      A,B
        AND     A
        JR      Z,NATIVE_2AA9
        SYSSUK  INDEXB
        DW      $2B0E
        LD      (IX+$0A),A

NATIVE_2AA9:
        LD      E,(IX+$05)
        LD      D,(IX+$09)
        LD      A,(IX+$0A)
        LD      BC,$000C
        LD      HL,$3700
        BIT     4,(IX+$00)
        JP      Z,$24CF
        PUSH    DE
        SYSSUK  INDEXW
        DW      $2AFF
        POP     HL
        ADD     HL,DE
        EX      DE,HL
        LD      HL,$3710
        JP      $24CF

NATIVE_2ACD:
        LD      A,(IX+$05)
        CP      $10
        JR      NC,NATIVE_2ADD
        LD      A,(IX+$01)
        AND     $F8
        LD      (IX+$01),A
        RET

NATIVE_2ADD:
        RES     5,(IX+$00)
        LD      HL,$4F13
        SET     1,(HL)
        RET

NATIVE_2AE7:
        RES     3,(IX+$0C)
        BIT     5,(IX+$00)
        RET     NZ
        SET     4,(IX+$00)
        LD      (IX+$0A),$08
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

NATIVE_2B19:
        LD      IY,$4E60
        LD      A,C
        SUB     (IY+$05)
        ADD     A,H
        CP      L
        RET     NC
        LD      A,B
        SUB     (IY+$09)
        ADD     A,D
        CP      E
        RET     NC
        SET     3,(IY+$0C)
        RET

NATIVE_2B30:
        LD      HL,$4F13
        LD      A,(HL)
        AND     A
        RET     Z
        RRA
        JR      C,NATIVE_2B78
        RRA
        LD      DE,RAM_SOUND_EVENTS_LOW
        JR      C,NATIVE_2B6A
        RRA
        JR      C,NATIVE_2B81
        SET     2,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

NATIVE_2B49:
        LD      ($4FFF),A
        LD      A,$20
        OUT     (MAGIC),A
        LD      HL,$0168
        LD      DE,$3100
        LD      C,$13

NATIVE_2B58:
        LD      B,$04

NATIVE_2B5A:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2B5A
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,NATIVE_2B58
        RET

NATIVE_2B6A:
        LD      (HL),$00
        EX      DE,HL
        SET     1,(HL)
        LD      HL,$4FDE
        SET     6,(HL)
        LD      A,$26
        JR      NATIVE_2B49

NATIVE_2B78:
        RES     0,(HL)
        SET     2,(HL)
        LD      DE,$7D63
        JR      NATIVE_2B88

NATIVE_2B81:
        RES     2,(HL)
        SET     0,(HL)
        LD      DE,$637D

NATIVE_2B88:
        LD      C,$02
        JR      Z,$2B8E
        LD      C,$06

;*******************************************************************************
; Write D and E to successive output ports.
;*******************************************************************************

WRITE_OUTPUT_PAIR:
        OUT     (C),D
        INC     C
        OUT     (C),E
        RET

NATIVE_2B94:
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
; Display packed decimal player values using inline UPI operands.
;*******************************************************************************

DISPLAY_PLAYER_COUNTS:
        RST     $38
        DB      DISNUM+1,$00,$55,$08,$84
        DW      $4F2B
        LD      A,($4FF3)
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$28,$55,$04,$84
        DW      $4F2D
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$50,$55,$0C,$84
        DW      $4F2F
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$78,$55,$04,$84
        DW      $4F31
        RET

NATIVE_2BD3:
        CALL    NATIVE_2BF8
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
        CALL    $2BF8
        ADD     HL,DE
        LD      BC,$C408
        LD      DE,$0148
        LD      IX,$020D
        DI      
        SYSTEM  DISNUM
        RET     

NATIVE_2BF8:
        LD      HL,$4F29

NATIVE_2BFB:
        LD      A,($4F26)
        LD      E,A
        LD      D,$00
        ADD     HL,DE
        RET

;*******************************************************************************
; Update randomized display and graphics state.
;*******************************************************************************

UPDATE_RANDOMIZED_DISPLAY:
        LD      A,$5F
        OUT     (COL1R),A
        CALL    $2C82
        CP      $F0
        LD      A,$04
        JR      NC,NATIVE_2C3A
        RST     $38
        DB      RANGED+1,$00
        LD      B,A
        RRCA    
        RRCA    
        RRCA    
        AND     $1F
        SUB     $0A
        CP      $0D
        JR      C,UPDATE_RANDOMIZED_DISPLAY
        LD      A,B
        OR      $07
        OUT     (COL1R),A
NATIVE_2C24:
        RST     $38
        DB      RANGED+1,$00
        AND     $03
        LD      C,A
        LD      B,A
        INC     B
        LD      A,$08

NATIVE_2C2E:
        RLA     
        DJNZ    NATIVE_2C2E
        LD      D,A
        AND     (HL)
        JR      NZ,NATIVE_2C24
        LD      A,D
        OR      (HL)
        AND     $F0
        OR      C

NATIVE_2C3A:
        LD      (HL),A
        AND     $0F
        SYSSUK  INDEXW
        DW      $2C97
        EXX     
        SYSSUK  INDEXW
        DW      $2CA1
        EX      DE,HL
        LD      D,$01
        DI      
        LD      A,$04
        OUT     (XPAND),A
        LD      A,$28
        OUT     (MAGIC),A
        LD      C,$08

NATIVE_2C54:
        EXX     
        LD      A,(DE)
        INC     DE
        EXX     
        CALL    FILL_DISPLAY_COLUMN
        SCF     
        RL      D
        DEC     C
        JR      NZ,NATIVE_2C54
        LD      C,$08

NATIVE_2C63:
        EXX     
        DEC     DE
        LD      A,(DE)
        EXX     
        RR      D
        CALL    FILL_DISPLAY_COLUMN
        DEC     C
        JR      NZ,NATIVE_2C63
        CALL    $2C82
        CP      $04
        JR      Z,NATIVE_2C7C
        LD      HL,$2CD3
        JP      $2ED9

NATIVE_2C7C:
        LD      HL,$4F12
        SET     5,(HL)
        RET     

NATIVE_2C82:
        LD      HL,$4F1F
        CALL    NATIVE_2BFB
        LD      A,(HL)
        RET

;*******************************************************************************
; Write a repeated value down display rows.
;*******************************************************************************

FILL_DISPLAY_COLUMN:
        LD      B,A

NATIVE_2C8B:
        LD      (HL),D
        INC     HL
        LD      (HL),D
        PUSH    DE
        LD      DE,$0027
        ADD     HL,DE
        POP     DE
        DJNZ    NATIVE_2C8B
        RET     

;*******************************************************************************
; Five pointers into the adjacent movement lookup table.
;*******************************************************************************
MOVEMENT_LOOKUP_POINTERS:
        DW      $2CCB
        DW      $2CC3
        DW      $2CBB
        DW      $2CB3
        DW      $2CAB

;*******************************************************************************
; Movement lookup values and signed coordinate data.
;*******************************************************************************
MOVEMENT_LOOKUP_VALUES:
        DB      $EE,$05,$86,$04,$1E,$03,$06,$02
        DB      $26,$00,$02,$03,$04,$05,$06,$07
        DB      $09,$0A,$01,$02,$03,$04,$05,$06
        DB      $07,$08,$01,$01,$02,$03,$04,$05
        DB      $06,$07,$01,$01,$02,$02,$03,$03
        DB      $04,$04,$01,$01,$01,$01

;*******************************************************************************
; Four movement lookup values.
;*******************************************************************************
MOVEMENT_LOOKUP_TAIL:
        DB      $01,$02,$02,$02

;*******************************************************************************
; Native copy descriptor and one-byte-wide six-row pattern.
;*******************************************************************************
PATTERN_COPY_RECORD:
        DB      $20,$2E,$07,$D8,$2C,$01,$06,$3F
        DB      $3F,$FF,$FF,$3F,$3F

;*******************************************************************************
; Select direction and initialize a free indexed object.
;*******************************************************************************
ALLOCATE_TRACKED_OBJECT:
PLAYER_1_TRIGGER:
        LD      E,$01
        JR      $2CEE
PLAYER_2_TRIGGER:
        LD      E,$02
        JR      $2CEE
PLAYER_3_TRIGGER:
        LD      E,$03
        JR      $2CEE
PLAYER_4_TRIGGER:
        LD      E,$04
        LD      A,($4F26)
        CP      E
        RET     NZ
        BIT     4,B
        RET     Z
        LD      A,($4F12)
        BIT     4,A
        RET     NZ
        LD      IY,$4E60
        BIT     4,(IY+$00)
        RET     NZ
        LD      IX,$4E77
        LD      B,$08
        LD      DE,$000A
        BIT     7,(IX+$00)
        JR      Z,$2D19
        ADD     IX,DE
        DJNZ    $2D0E
        RET     
        BIT     5,(IY+$00)
        RET     NZ
        LD      HL,RAM_SOUND_EVENTS_HIGH
        SET     1,(HL)
        LD      A,(IY+$0A)
        OR      $80
        LD      (IX+$00),A
        AND     $07
        RST     $38
        DB      INDEXW+1,$40,$2D
        LD      A,E
        ADD     A,(IY+$05)
        LD      (IX+$01),A
        LD      A,D
        ADD     A,(IY+$09)
        LD      (IX+$02),A
        RET     

;*******************************************************************************
; Eight signed coordinate pairs.
;*******************************************************************************
OBJECT_COORDINATE_DELTAS:
        DB      $03,$FC,$0A,$FC,$0A,$03,$0A,$0A
        DB      $03,$0A,$FD,$0A,$FC,$03,$FC,$FC

NATIVE_2D50:
        LD      HL,$4E77
        LD      B,$08

NATIVE_2D55:
        CALL    NATIVE_2D6E
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_2D55
        RET

NATIVE_2D5F:
        LD      HL,$4E7A
        LD      B,$08

NATIVE_2D64:
        CALL    NATIVE_2DC2
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_2D64
        RET

NATIVE_2D6E:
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
        LD      HL,$2DB2
        ADD     HL,DE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        INC     HL
        LD      A,(HL)
        ADD     A,E
        CP      $A0
        JR      NC,NATIVE_2DAE
        LD      (HL),A
        LD      E,A
        INC     HL
        LD      A,(HL)
        ADD     A,D
        CP      $08
        JR      C,NATIVE_2DAE
        CP      $5B
        JR      NC,NATIVE_2DAE
        LD      (HL),A
        LD      D,A
        INC     HL
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_2DA4
        INC     HL
        INC     HL
        INC     HL

NATIVE_2DA4:
        CALL    NATIVE_24F8
        POP     HL
        SET     5,(HL)
        SET     7,(HL)
        POP     HL
        RET

NATIVE_2DAE:
        POP     HL
        SET     6,(HL)
        RET

;*******************************************************************************
; Eight signed coordinate-delta pairs.
;*******************************************************************************

OBJECT_DELTA_TABLE:
        DB      $00,$FE,$02,$FE,$02,$00,$02,$02
        DB      $00,$02,$FE,$02,$FE,$00,$FE,$FE

NATIVE_2DC2:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,NATIVE_2DEA
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,(INTST)
        CALL    NATIVE_2DEA
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        PUSH    HL
        POP     IX
        SET     5,(IX-$03)
        RET

NATIVE_2DEA:
        BIT     4,(HL)
        LD      DE,$0003
        JR      Z,NATIVE_2DF2
        ADD     HL,DE

NATIVE_2DF2:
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

NATIVE_2DFE:
        LD      IY,$4E77
        LD      B,$08

NATIVE_2E04:
        PUSH    BC
        CALL    NATIVE_2E11
        POP     BC
        LD      DE,$000A
        ADD     IY,DE
        DJNZ    NATIVE_2E04
        RET

NATIVE_2E11:
        LD      B,(IY+$00)
        BIT     7,B
        RET     Z
        BIT     7,(IY+$03)
        RET     NZ
        BIT     6,B
        JR      NZ,NATIVE_2E48
        BIT     5,B
        RET     Z
        LD      A,(IY+$01)
        CP      $98
        JR      C,NATIVE_2E51
        LD      HL,$4F12
        BIT     5,(HL)
        JR      NZ,NATIVE_2E48
        LD      A,(IY+$02)
        SUB     $2F
        CP      $02
        JR      NC,NATIVE_2E48
        SET     5,(HL)
        LD      HL,RAM_SOUND_EVENTS_MIDDLE
        SET     3,(HL)
        LD      HL,$2CD3
        DI
        CALL    $2ED9

NATIVE_2E48:
        LD      (IY+$00),$00
        SET     7,(IY+$03)
        RET

NATIVE_2E51:
        CALL    NATIVE_21FD
        CALL    NATIVE_2E6E
        CALL    NATIVE_23C5
        CALL    NATIVE_2E6E
        CALL    NATIVE_2680
        CALL    NATIVE_2E6E
        CALL    NATIVE_2924
        CALL    NATIVE_2E6E
        RES     5,(IY+$00)
        RET

NATIVE_2E6E:
        BIT     7,(IX+$00)
        RET     Z
        JR      NATIVE_2E8E

NATIVE_2E75:
        LD      IY,$4E77
        EXX
        LD      B,$08
        LD      DE,$000A

NATIVE_2E7F:
        EXX
        CALL    NATIVE_2E89
        EXX
        ADD     IY,DE
        DJNZ    NATIVE_2E7F
        RET

NATIVE_2E89:
        BIT     7,(IY+$00)
        RET     Z

NATIVE_2E8E:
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

;*******************************************************************************
; Decrement a nonzero record counter.
;*******************************************************************************

DECREMENT_RECORD_COUNT:
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_2EAC
        DEC     (HL)
        RET

NATIVE_2EAC:
        INC     HL

;*******************************************************************************
; Refresh object state and collision flags.
;*******************************************************************************

REFRESH_OBJECT_FLAGS:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,$2ED0
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,(INTST)
        CALL    $2ED0
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        SET     3,(HL)

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS_2ECF:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_2ED8
        ADD     HL,DE

NATIVE_2ED8:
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

NATIVE_2EF3:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_2EF7:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2EF7
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_2EF3
        RET

;*******************************************************************************
; Calculate relative object coordinates and update render state.
;*******************************************************************************

CALCULATE_RELATIVE_OBJECT:
        LD      A,$01
        LD      ($4FD8),A
        LD      IX,$4EFC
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
        DW      $2FA6
        LD      B,A
        LD      IY,$4E60
        LD      A,(IX+$03)
        SUB     (IY+$05)
        LD      E,$00
        JR      NC,NATIVE_2F34
        ADD     A,B
        JR      C,NATIVE_2F34
        SET     0,E
        NEG     

NATIVE_2F34:
        LD      D,A
        CP      $16
        JR      NC,NATIVE_2F3B
        SET     2,E

NATIVE_2F3B:
        LD      A,(IX+$04)
        SUB     (IY+$09)
        JR      NC,NATIVE_2F4A
        ADD     A,B
        JR      C,NATIVE_2F4A
        SET     1,E
        NEG     

NATIVE_2F4A:
        CP      $16
        JR      NC,NATIVE_2F50
        SET     3,E

NATIVE_2F50:
        EX      AF,AF'
        LD      C,$80
        LD      A,E
        AND     $0C
        CP      $0C
        JR      NZ,NATIVE_2F5C
        SET     5,C

NATIVE_2F5C:
        EX      AF,AF'
        SRL     B
        CP      D
        JR      C,NATIVE_2F81
        SET     4,C
        LD      A,(IX+$04)
        BIT     1,E
        JR      Z,NATIVE_2F71
        ADD     A,B
        ADD     A,B
        ADD     A,$02
        JR      NATIVE_2F79

NATIVE_2F71:
        SUB     $0A
        BIT     5,C
        JR      Z,NATIVE_2F79
        SUB     $08

NATIVE_2F79:
        LD      D,A
        LD      A,(IX+$03)
        ADD     A,B
        LD      E,A
        JR      NATIVE_2F9C

NATIVE_2F81:
        LD      A,(IX+$03)
        BIT     0,E
        JR      Z,NATIVE_2F8E
        ADD     A,B
        ADD     A,B
        ADD     A,$06
        JR      NATIVE_2F96

NATIVE_2F8E:
        SUB     $0E
        BIT     5,C
        JR      Z,NATIVE_2F96
        SUB     $08

NATIVE_2F96:
        LD      E,A
        LD      A,(IX+$04)
        ADD     A,B
        LD      D,A

NATIVE_2F9C:
        LD      HL,$4F0D
        PUSH    HL
        CALL    $24F8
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
        JP      Z,NATIVE_2FB1
        INC     (HL)

NATIVE_2FB1:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,NATIVE_2FCC
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,(INTST)
        PUSH    HL
        CALL    NATIVE_2FCC
        POP     HL
        IN      A,(INTST)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

NATIVE_2FCC:
        BIT     4,(HL)
        JR      Z,NATIVE_2FE5
        LD      DE,$300E
        BIT     5,(HL)
        LD      A,$08
        JR      Z,NATIVE_2FDB
        LD      A,$10

NATIVE_2FDB:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      NATIVE_2FF8

NATIVE_2FE5:
        LD      DE,$3006
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,NATIVE_2FF4
        LD      C,$24
        LD      A,$04

NATIVE_2FF4:
        EXX
        LD      B,$02
        EXX

NATIVE_2FF8:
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
        JP      $2EF3

;*******************************************************************************
; Pattern rendering values.
;*******************************************************************************
RENDER_MODE_DATA:
        DB      $A0,$A2,$0A,$08,$0A,$08,$A0,$A2
        DB      $20,$20,$80,$80,$20,$20,$80,$20
        DB      $20,$20,$80,$80,$20,$20,$80,$20

;*******************************************************************************
; Five payload bytes immediately preceding the next complete load record.
;*******************************************************************************
LOAD_RECORD_FRAGMENT_301E:
        DB      $D1,$19,$EB,$E1,$C9

;*******************************************************************************
; Embedded byte-count / big-endian load address / payload records.
;*******************************************************************************
DEVELOPMENT_LOAD_RECORDS_3023:
        DB      $08,$2B,$A9 ; $2BA9 payload
        DB      $FF,$37,$00,$55,$08,$84,$2B,$4F
        DB      $08,$2B,$B1 ; $2BB1 payload
        DB      $3A,$F3,$4F,$3D,$C8,$FF,$37,$28
        DB      $08,$2B,$B9 ; $2BB9 payload
        DB      $55,$04,$84,$2D,$4F,$3D,$C8,$FF
        DB      $08,$2B,$C1 ; $2BC1 payload
        DB      $37,$50,$55,$0C,$84,$2F,$4F,$3D
        DB      $08,$2B,$C9 ; $2BC9 payload
        DB      $C8,$FF,$37,$78,$55,$04,$84,$31
        DB      $08,$2B,$D1 ; $2BD1 payload
        DB      $4F,$C9,$CD,$F8,$2B,$19,$79,$86
        DB      $08,$2B,$D9 ; $2BD9 payload
        DB      $27,$77,$23,$78,$8E,$27,$77,$21
        DB      $08,$2B,$E1 ; $2BE1 payload
        DB      $DE,$4F,$CB,$FE,$C9,$CD,$F8,$2B
        DB      $08,$2B,$E9 ; $2BE9 payload
        DB      $19,$01,$08,$C4,$11,$48,$01,$DD
        DB      $08,$2B,$F1 ; $2BF1 payload
        DB      $21,$0D,$02,$F3,$FF,$36,$C9,$21
        DB      $08,$2B,$F9 ; $2BF9 payload
        DB      $29,$4F,$3A,$26,$4F,$5F,$16,$00
        DB      $02,$2C,$01 ; $2C01 payload
        DB      $19,$C9
        DB      $08,$2C,$03 ; $2C03 payload
        DB      $3E,$5F,$D3,$01,$CD,$82,$2C,$FE
        DB      $08,$2C,$0B ; $2C0B payload
        DB      $F0,$3E,$04,$30,$2A,$FF,$77,$00
        DB      $08,$2C,$13 ; $2C13 payload
        DB      $47,$0F,$0F,$0F,$E6,$1F,$D6,$0A
        DB      $08,$2C,$1B ; $2C1B payload
        DB      $FE,$0D,$38,$E4,$78,$F6,$07,$D3
        DB      $08,$2C,$23 ; $2C23 payload
        DB      $01,$FF,$77,$00,$E6,$03,$4F,$47
        DB      $08,$2C,$2B ; $2C2B payload
        DB      $04,$3E,$08,$17,$10,$FD,$57,$A6
        DB      $08,$2C,$33 ; $2C33 payload
        DB      $20,$EF,$7A,$B6,$E6,$F0,$B1,$77
        DB      $08,$2C,$3B ; $2C3B payload
        DB      $E6,$0F,$FF,$5B,$97,$2C,$D9,$FF

;*******************************************************************************
; Partial record at the end of this embedded region.
;*******************************************************************************
LOAD_RECORD_FRAGMENT_30F9:
        DB      $08,$2C,$43,$5B,$A1,$2C,$EB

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
; Bank 1
SOUND_EVENT_00:
        DB      $02
        DW      SOUND_STREAM_31E1
SOUND_EVENT_01:
        DB      $01
        DW      SOUND_STREAM_31F6
SOUND_EVENT_02:
        DB      $03
        DW      SOUND_STREAM_320B
SOUND_EVENT_03:
        DB      $02
        DW      SOUND_STREAM_3235
SOUND_EVENT_04:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_05:
        DB      $02
        DW      SOUND_STREAM_3298
SOUND_EVENT_06:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_07:
        DB      $02
        DW      SOUND_STREAM_3194
; Bank 2
SOUND_EVENT_08:
        DB      $02
        DW      SOUND_STREAM_31A5
SOUND_EVENT_09:
        DB      $02
        DW      SOUND_STREAM_3220
SOUND_EVENT_10:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_11:
        DB      $02
        DW      SOUND_STREAM_32C9
SOUND_EVENT_12:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_13:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_14:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_15:
        DB      $02
        DW      SOUND_STREAM_3194
; Bank 3
SOUND_EVENT_16:
        DB      $02
        DW      SOUND_STREAM_31B7
SOUND_EVENT_17:
        DB      $03
        DW      SOUND_STREAM_327E
SOUND_EVENT_18:
        DB      $02
        DW      SOUND_STREAM_326B
SOUND_EVENT_19:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_20:
        DB      $02
        DW      SOUND_STREAM_324E
SOUND_EVENT_21:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_22:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_23:
        DB      $02
        DW      SOUND_STREAM_3194

SOUND_STREAM_3194:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$37
        DB      SND_PORT_12,$4F
        DB      SND_PORT_13,$2C
        DB      SND_PORT_14,$00
        DB      SND_PORT_15,$0F
        DB      SND_PORT_16,$FF
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_31A5:
        DB      $0C,$00,$30,$01,$37,$02,$4F,$03
        DB      $2C,$04,$81,$05,$0E,$06,$FC,$0B
        DB      $68,$0C

SOUND_STREAM_31B7:
        DB      $0C,$00,$30,$06,$FE,$05,$0F,$04
        DB      $81,$03,$3E,$02,$A8,$01,$6A,$0B
        DB      $42,$03,$37,$02,$85,$01,$5E,$0B
        DB      $16,$03,$34,$02,$7E,$01,$54,$0B
        DB      $34,$03,$3E,$02,$A8,$01,$6A,$0B
        DB      $34,$0C

SOUND_STREAM_31E1:
        DB      SND_PORT_10,$80
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$40
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_MODULATOR_1,$90,$02,$40,$C0,$00,$10
        DB      SND_YIELD,$01

SOUND_STREAM_31F6:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$40
        DB      SND_PORT_12,$50
        DB      SND_PORT_13,$60
        DB      SND_PORT_15,$04
        DB      SND_PORT_16,$44
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$60
        DB      SND_YIELD,$10
        DB      SND_JUMP
        DW      SOUND_STREAM_31F6

SOUND_STREAM_320B:
        DB      SND_PORT_10,$14
        DB      SND_PORT_11,$14
        DB      SND_PORT_12,$1E
        DB      SND_PORT_13,$28
        DB      SND_PORT_15,$0A
        DB      SND_PORT_16,$AA
        DB      SND_MODULATOR_1,$9C,$01,$20,$60,$01,$10
        DB      SND_YIELD,$01

SOUND_STREAM_3220:
        DB      SND_PORT_10,$1E
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$28
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$20
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_3235:
        DB      SND_PORT_10,$50
        DB      SND_PORT_11,$30
        DB      SND_PORT_12,$38
        DB      SND_PORT_13,$40
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$54
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$50
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_324E:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$28
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_15,$00
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$04
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_326B:
        DB      SND_PORT_10,$50
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$30
        DB      SND_PORT_13,$40
        DB      SND_PORT_15,$37
        DB      SND_PORT_16,$77
        DB      SND_PORT_17,$07
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$20
        DB      SND_END

SOUND_STREAM_327E:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$25
        DB      SND_PORT_13,$2A
        DB      SND_PORT_15,$18
        DB      SND_PORT_16,$88
        DB      SND_PORT_17,$44
        DB      SND_MODULATOR_1,$81,$01,$04,$44,$01,$17
        DB      SND_AUX_COUNTDOWN,$08
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_3298:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$5E
        DB      SND_PORT_12,$4A
        DB      SND_PORT_13,$3E
        DB      SND_PORT_14,$81
        DB      SND_PORT_15,$06
        DB      SND_PORT_16,$66
        DB      SND_MODULATOR_1,$84,$0F,$81,$8D,$01,$14
        DB      SND_YIELD,$02

SOUND_STREAM_32AF:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$27
        DB      SND_PORT_13,$35
        DB      SND_PORT_15,$18
        DB      SND_PORT_16,$88
        DB      SND_PORT_17,$20
        DB      SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_32C9:
        DB      SND_PORT_10,$03
        DB      SND_PORT_11,$70
        DB      SND_PORT_12,$40
        DB      SND_PORT_13,$90
        DB      SND_PORT_15,$3E
        DB      SND_PORT_16,$EE
        DB      SND_PORT_17,$08
        DB      SND_MODULATOR_1,$83,$14,$08,$48,$10,$17
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$40
        DB      SND_END

;*******************************************************************************
; Two payload bytes preceding the next complete load record.
;*******************************************************************************
LOAD_RECORD_FRAGMENT_32E3:
        DB      $24,$E1

;*******************************************************************************
; Embedded byte-count / big-endian load address / payload records.
;*******************************************************************************
DEVELOPMENT_LOAD_RECORDS_32E5:
        DB      $08,$2D,$A8 ; $2DA8 payload
        DB      $CB,$EE,$CB,$FE,$E1,$C9,$E1,$CB
        DB      $08,$2D,$B0 ; $2DB0 payload
        DB      $F6,$C9,$00,$FE,$02,$FE,$02,$00
        DB      $08,$2D,$B8 ; $2DB8 payload
        DB      $02,$02,$00,$02,$FE,$02,$FE,$00
        DB      $08,$2D,$C0 ; $2DC0 payload
        DB      $FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5
        DB      $08,$2D,$C8 ; $2DC8 payload
        DB      $CB,$76,$CB,$B6,$C4,$EA,$2D,$E1
        DB      $08,$2D,$D0 ; $2DD0 payload
        DB      $CB,$6E,$C8,$7E,$EE,$70,$77,$E5
        DB      $08,$2D,$D8 ; $2DD8 payload
        DB      $DB,$08,$CD,$EA,$2D,$E1,$DB,$08
        DB      $08,$2D,$E0 ; $2DE0 payload
        DB      $A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD
        DB      $08,$2D,$E8 ; $2DE8 payload
        DB      $EE,$C9,$CB,$66,$11,$03,$00,$28
        DB      $08,$2D,$F0 ; $2DF0 payload
        DB      $01,$19,$23,$7E,$D3,$0C,$23,$5E
        DB      $06,$2D,$F8 ; $2DF8 payload
        DB      $23,$56,$EB,$36,$80,$C9
        DB      $08,$2D,$FE ; $2DFE payload
        DB      $FD,$21,$77,$4E,$06,$08,$C5,$CD
        DB      $08,$2E,$06 ; $2E06 payload
        DB      $11,$2E,$C1,$11,$0A,$00,$FD,$19
        DB      $08,$2E,$0E ; $2E0E payload
        DB      $10,$F4,$C9,$FD,$46,$00,$CB,$78
        DB      $08,$2E,$16 ; $2E16 payload
        DB      $C8,$FD,$CB,$03,$7E,$C0,$CB,$70
        DB      $08,$2E,$1E ; $2E1E payload
        DB      $20,$28,$CB,$68,$C8,$FD,$7E,$01
        DB      $08,$2E,$26 ; $2E26 payload
        DB      $FE,$98,$38,$27,$21,$12,$4F,$CB
        DB      $08,$2E,$2E ; $2E2E payload
        DB      $6E,$20,$17,$FD,$7E,$02,$D6,$2F
        DB      $08,$2E,$36 ; $2E36 payload
        DB      $FE,$02,$30,$0E,$CB,$EE,$21,$41
        DB      $08,$2E,$3E ; $2E3E payload
        DB      $4F,$CB,$DE,$21,$D3,$2C,$F3,$CD
        DB      $08,$2E,$46 ; $2E46 payload
        DB      $D9,$2E,$FD,$36,$00,$00,$FD,$CB
        DB      $08,$2E,$4E ; $2E4E payload
        DB      $03,$FE,$C9,$CD,$FD,$21,$CD,$6E
        DB      $08,$2E,$56 ; $2E56 payload
        DB      $2E,$CD,$C5,$23,$CD,$6E,$2E,$CD
        DB      $08,$2E,$5E ; $2E5E payload
        DB      $80,$26,$CD,$6E,$2E,$CD,$24,$29
        DB      $08,$2E,$66 ; $2E66 payload
        DB      $CD,$6E,$2E,$FD,$CB,$00,$AE,$C9
        DB      $08,$2E,$6E ; $2E6E payload
        DB      $DD,$CB,$00,$7E,$C8,$18,$19,$C3

;*******************************************************************************
; Bytes following final complete load record; relationship to sound entry remains under study.
;*******************************************************************************
LOAD_RECORD_TRAILER_3401:
        DB      $DA,$34,$C3,$09,$34,$C3,$37,$35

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

SOUND_SELECT_342F:
        SRL     A
        JR      C,SOUND_SELECT_3439
        INC     DE
        INC     DE
        INC     DE
        JR      NZ,SOUND_SELECT_342F
        RET

SOUND_SELECT_3439:
        LD      HL,RAM_SOUND_PRIORITY
        PUSH    HL
        LD      A,(HL)
        DEC     A
        JR      NZ,SOUND_SELECT_3447
        LD      HL,(RAM_SOUND_STREAM)
        LD      (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_3447:
        LD      A,(DE)
        INC     HL
        POP     HL
        CP      (HL)
        RET     C
        JR      NZ,SOUND_SELECT_3454
        LD      A,(RAM_SOUND_AUX_COUNTDOWN)
        AND     A
        RET     NZ
        LD      A,(HL)

SOUND_SELECT_3454:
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
        LD      HL,(RAM_SOUND_SAVED_STREAM)
        LD      A,H
        OR      L
        JR      Z,SOUND_RESET
        CALL    SOUND_DISABLE_MODULATORS
        LD      (RAM_SOUND_STREAM),HL
        LD      A,$01
        LD      (RAM_SOUND_PRIORITY),A
        RET

SOUND_RESET:
        CALL    SOUND_DISABLE_MODULATORS
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      (RAM_SOUND_PRIORITY),A
        LD      H,A
        LD      L,A
        LD      (RAM_SOUND_SAVED_STREAM),HL
        LD      BC,$0818

SOUND_34EB:
        OUT     (C),A
        DJNZ    SOUND_34EB
        RET

SOUND_SETUP_MODULATOR_1:
        LD      HL,RAM_SOUND_MODULATOR_1
        JR      SOUND_34F8

SOUND_SETUP_MODULATOR_2:
        LD      HL,RAM_SOUND_MODULATOR_2

SOUND_34F8:
        CALL    SOUND_COPY_BYTE
        BIT     2,A
        JR      Z,SOUND_3504
        LD      A,$FF
        LD      (RAM_SOUND_COUNTDOWN),A

SOUND_3504:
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
        DW      SOUND_SETUP_MODULATOR_1 ; command $08
        DW      SOUND_SETUP_MODULATOR_2 ; command $09
        DW      SOUND_SET_AUX_COUNTDOWN ; command $0A
        DW      SOUND_YIELD ; command $0B
        DW      SOUND_END_STREAM ; command $0C
        DW      SOUND_JUMP_STREAM ; command $0D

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
        JR      NC,SOUND_3572
        LD      (HL),$01

SOUND_3572:
        LD      A,(HL)
        BIT     0,C
        JR      Z,SOUND_3579
        NEG

SOUND_3579:
        INC     HL
        BIT     4,C
        JR      NZ,SOUND_35A9
        ADD     A,(HL)
        LD      (HL),A
        LD      B,E
        CP      E
        JR      C,SOUND_358E
        LD      B,D
        CP      D
        JR      NC,SOUND_358E

SOUND_3588:
        INC     HL
        LD      C,(HL)
        OUT     (C),A
        POP     DE
        RET

SOUND_358E:
        BIT     1,C
        JR      Z,SOUND_3599
        LD      A,C
        XOR     $01
        EX      (SP),HL
        LD      (HL),A
        EX      (SP),HL
        LD      C,A

SOUND_3599:
        BIT     0,C
        LD      (HL),D
        JR      NZ,SOUND_359F
        LD      (HL),E

SOUND_359F:
        LD      A,B
        BIT     3,C
        JR      Z,SOUND_35A7
        DEC     HL
        INC     (HL)
        INC     HL

SOUND_35A7:
        JR      SOUND_3588

SOUND_35A9:
        LD      A,D
        SUB     E
        LD      B,A
        LD      A,R

SOUND_35AE:
        SUB     B
        JP      NC,SOUND_35AE
        ADD     A,B
        ADD     A,E
        JR      SOUND_3588

SOUND_HOLD_COUNTDOWN:
        LD      A,$02
        LD      (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC     (HL)
        RET

;*******************************************************************************
; Two payload bytes preceding the next complete load record.
;*******************************************************************************
LOAD_RECORD_FRAGMENT_35BE:
        DB      $7E,$C8

;*******************************************************************************
; Embedded byte-count / big-endian load address / payload records.
;*******************************************************************************
DEVELOPMENT_LOAD_RECORDS_35C0:
        DB      $08,$2F,$BA ; $2FBA payload
        DB      $7E,$EE,$81,$77,$DB,$08,$E5,$CD
        DB      $08,$2F,$C2 ; $2FC2 payload
        DB      $CC,$2F,$E1,$DB,$08,$A7,$C8,$CB
        DB      $08,$2F,$CA ; $2FCA payload
        DB      $F6,$C9,$CB,$66,$28,$15,$11,$0E
        DB      $08,$2F,$D2 ; $2FD2 payload
        DB      $30,$CB,$6E,$3E,$08,$28,$02,$3E
        DB      $08,$2F,$DA ; $2FDA payload
        DB      $10,$D9,$47,$D9,$0E,$27,$3E,$01
        DB      $08,$2F,$E2 ; $2FE2 payload
        DB      $C3,$F8,$2F,$11,$06,$30,$CB,$6E
        DB      $08,$2F,$EA ; $2FEA payload
        DB      $0E,$26,$3E,$02,$28,$04,$0E,$24
        DB      $08,$2F,$F2 ; $2FF2 payload
        DB      $3E,$04,$D9,$06,$02,$D9,$08,$23
        DB      $08,$2F,$FA ; $2FFA payload
        DB      $7E,$D3,$0C,$23,$7E,$23,$66,$6F
        DB      $08,$30,$02 ; $3002 payload
        DB      $D9,$C3,$F3,$2E,$A0,$A2,$0A,$08
        DB      $08,$30,$0A ; $300A payload
        DB      $0A,$08,$A0,$A2,$20,$20,$80,$80
        DB      $08,$30,$12 ; $3012 payload
        DB      $20,$20,$80,$20,$20,$20,$80,$80
        DB      $04,$30,$1A ; $301A payload
        DB      $20,$20,$80,$20

;*******************************************************************************
; Zero byte following the final load record.
;*******************************************************************************
LOAD_RECORD_TERMINATOR:
        DB      $00

;*******************************************************************************
; Original embedded text.
;*******************************************************************************
DEVELOPMENT_DIRECTORY_MESSAGE:
        DB      "EN ERROR - END OF DIRECTORY",0

; ROM fill bytes ($3668–$36FF).
ROM_FILL_3668:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW      PATTERN_3778
        DW      PATTERN_3788
        DW      PATTERN_3798
        DW      PATTERN_37A6
        DW      PATTERN_37B6
        DW      PATTERN_37C6
        DW      PATTERN_37D6
        DW      PATTERN_37E4
        DW      PATTERN_37F4
        DW      PATTERN_3814
        DW      PATTERN_3834
        DW      PATTERN_3854
        DW      PATTERN_3874
        DW      PATTERN_3886
        DW      PATTERN_3894
        DW      PATTERN_389A
        DW      PATTERN_389E
        DW      PATTERN_38A4
        DW      PATTERN_38B6
        DW      PATTERN_38DC
        DW      PATTERN_391E
        DW      PATTERN_3930
        DW      PATTERN_3940
        DW      PATTERN_3952
        DW      PATTERN_3964
        DW      PATTERN_3964
        DW      PATTERN_3972
        DW      PATTERN_3972
        DW      PATTERN_3980
        DW      PATTERN_3986
        DW      PATTERN_398C
        DW      PATTERN_3980
        DW      PATTERN_3996
        DW      PATTERN_3996
        DW      PATTERN_39A2
        DW      PATTERN_39A2
        DW      PATTERN_39AE
        DW      PATTERN_39BA
        DW      PATTERN_39AE
        DW      PATTERN_39BA
        DW      PATTERN_39C6
        DW      PATTERN_39C6
        DW      PATTERN_39CA
        DW      PATTERN_39CA
        DW      PATTERN_39CE
        DW      PATTERN_39CE
        DW      PATTERN_39D4
        DW      PATTERN_39D4
        DW      PATTERN_39DA
        DW      PATTERN_39DA
        DW      PATTERN_39E8
        DW      PATTERN_39E8
        DW      PATTERN_39F6
        DW      PATTERN_39F6
        DW      PATTERN_3A08
        DW      PATTERN_3A08
        DW      PATTERN_3A1A
        DW      PATTERN_3A20
        DW      PATTERN_3A2E
        DW      PATTERN_3A1A

;*******************************************************************************
; PATTERN_3778
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3778:
        DB      $02,$07 ; Width, height
        DB      $03,$00 ; . . . 3 . . . .
        DB      $03,$00 ; . . . 3 . . . .
        DB      $0F,$C0 ; . . 3 3 3 . . .
        DB      $0E,$C0 ; . . 3 2 3 . . .
        DB      $3E,$F0 ; . 3 3 2 3 3 . .
        DB      $38,$B0 ; . 3 2 . 2 3 . .
        DB      $30,$30 ; . 3 . . . 3 . .

;*******************************************************************************
; PATTERN_3788
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3788:
        DB      $02,$07 ; Width, height
        DB      $00,$3C ; . . . . . 3 3 .
        DB      $03,$FC ; . . . 3 3 3 3 .
        DB      $3F,$B0 ; . 3 3 3 2 3 . .
        DB      $FA,$F0 ; 3 3 2 2 3 3 . .
        DB      $EA,$C0 ; 3 2 2 2 3 . . .
        DB      $0B,$C0 ; . . 2 3 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3798
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3798:
        DB      $02,$06 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $FC,$00 ; 3 3 3 . . . . .
        DB      $2F,$C0 ; . 2 3 3 3 . . .
        DB      $0A,$FC ; . . 2 2 3 3 3 .
        DB      $2F,$C0 ; . 2 3 3 3 . . .
        DB      $FC,$00 ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_37A6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37A6:
        DB      $02,$07 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $0B,$C0 ; . . 2 3 3 . . .
        DB      $EA,$C0 ; 3 2 2 2 3 . . .
        DB      $FA,$F0 ; 3 3 2 2 3 3 . .
        DB      $3F,$B0 ; . 3 3 3 2 3 . .
        DB      $03,$FC ; . . . 3 3 3 3 .
        DB      $00,$3C ; . . . . . 3 3 .

;*******************************************************************************
; PATTERN_37B6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37B6:
        DB      $02,$07 ; Width, height
        DB      $30,$30 ; . 3 . . . 3 . .
        DB      $38,$B0 ; . 3 2 . 2 3 . .
        DB      $3E,$F0 ; . 3 3 2 3 3 . .
        DB      $0E,$C0 ; . . 3 2 3 . . .
        DB      $0F,$C0 ; . . 3 3 3 . . .
        DB      $03,$00 ; . . . 3 . . . .
        DB      $03,$00 ; . . . 3 . . . .

;*******************************************************************************
; PATTERN_37C6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37C6:
        DB      $02,$07 ; Width, height
        DB      $00,$F0 ; . . . . 3 3 . .
        DB      $03,$E0 ; . . . 3 3 2 . .
        DB      $03,$AB ; . . . 3 2 2 2 3
        DB      $0F,$AF ; . . 3 3 2 2 3 3
        DB      $0E,$FC ; . . 3 2 3 3 3 .
        DB      $3F,$C0 ; . 3 3 3 3 . . .
        DB      $3C,$00 ; . 3 3 . . . . .

;*******************************************************************************
; PATTERN_37D6
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_37D6:
        DB      $02,$06 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $00,$FC ; . . . . 3 3 3 .
        DB      $0F,$E0 ; . . 3 3 3 2 . .
        DB      $FE,$80 ; 3 3 3 2 2 . . .
        DB      $0F,$E0 ; . . 3 3 3 2 . .
        DB      $00,$FC ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_37E4
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37E4:
        DB      $02,$07 ; Width, height
        DB      $F0,$00 ; 3 3 . . . . . .
        DB      $FF,$00 ; 3 3 3 3 . . . .
        DB      $3B,$F0 ; . 3 2 3 3 3 . .
        DB      $3E,$BC ; . 3 3 2 2 3 3 .
        DB      $0E,$AC ; . . 3 2 2 2 3 .
        DB      $0F,$80 ; . . 3 3 2 . . .
        DB      $03,$C0 ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_37F4
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_37F4:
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
; PATTERN_3814
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3814:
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
; PATTERN_3834
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3834:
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
; PATTERN_3854
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3854:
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
; PATTERN_3874
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3874:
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
; PATTERN_3886
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3886:
        DB      $02,$06 ; Width, height
        DB      $0A,$00 ; . . 2 2 . . . .
        DB      $25,$80 ; . 2 1 1 2 . . .
        DB      $80,$60 ; 2 . . . 1 2 . .
        DB      $91,$20 ; 2 1 . 1 . 2 . .
        DB      $24,$80 ; . 2 1 . 2 . . .
        DB      $0A,$00 ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3894
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3894:
        DB      $01,$04 ; Width, height
        DB      $28     ; . 2 2 .
        DB      $92     ; 2 1 . 2
        DB      $86     ; 2 . 1 2
        DB      $28     ; . 2 2 .

;*******************************************************************************
; PATTERN_389A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_389A:
        DB      $01,$02 ; Width, height
        DB      $90     ; 2 1 . .
        DB      $60     ; 1 2 . .

;*******************************************************************************
; PATTERN_389E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_389E:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $5A     ; 1 1 2 2
        DB      $59     ; 1 1 2 1
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_38A4
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_38A4:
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
; PATTERN_38B6
; 3 bytes/row = 12 pixels wide, 12 rows
;*******************************************************************************
PATTERN_38B6:
        DB      $03,$0C     ; Width, height
        DB      $00,$14,$00 ; . . . . . 1 1 . . . . .
        DB      $00,$55,$00 ; . . . . 1 1 1 1 . . . .
        DB      $01,$59,$40 ; . . . 1 1 1 2 1 1 . . .
        DB      $05,$56,$50 ; . . 1 1 1 1 1 2 1 1 . .
        DB      $15,$55,$94 ; . 1 1 1 1 1 1 1 2 1 1 .
        DB      $5F,$F5,$95 ; 1 1 3 3 3 3 1 1 2 1 1 1
        DB      $57,$FD,$55 ; 1 1 1 3 3 3 3 1 1 1 1 1
        DB      $15,$FD,$54 ; . 1 1 1 3 3 3 1 1 1 1 .
        DB      $05,$5D,$50 ; . . 1 1 1 1 3 1 1 1 . .
        DB      $01,$0D,$40 ; . . . 1 . . 3 1 1 . . .
        DB      $00,$55,$00 ; . . . . 1 1 1 1 . . . .
        DB      $00,$14,$00 ; . . . . . 1 1 . . . . .

;*******************************************************************************
; PATTERN_38DC
; 4 bytes/row = 16 pixels wide, 16 rows
;*******************************************************************************
PATTERN_38DC:
        DB      $04,$10         ; Width, height
        DB      $00,$0F,$F0,$00 ; . . . . . . 3 3 3 3 . . . . . .
        DB      $00,$3F,$FC,$00 ; . . . . . 3 3 3 3 3 3 . . . . .
        DB      $00,$FF,$EF,$00 ; . . . . 3 3 3 3 3 2 3 3 . . . .
        DB      $03,$F7,$FB,$C0 ; . . . 3 3 3 1 3 3 3 2 3 3 . . .
        DB      $0F,$F5,$FA,$F0 ; . . 3 3 3 3 1 1 3 3 2 2 3 3 . .
        DB      $3F,$57,$FB,$FC ; . 3 3 3 1 1 1 3 3 3 2 3 3 3 3 .
        DB      $FF,$F7,$EA,$FF ; 3 3 3 3 3 3 1 3 3 2 2 2 3 3 3 3
        DB      $EF,$FF,$FF,$FF ; 3 2 3 3 3 3 3 3 3 3 3 3 3 3 3 3
        DB      $EA,$BF,$FF,$FF ; 3 2 2 2 2 3 3 3 3 3 3 3 3 3 3 3
        DB      $FE,$AF,$D5,$7F ; 3 3 3 2 2 2 3 3 3 1 1 1 1 3 3 3
        DB      $3F,$EF,$57,$FC ; . 3 3 3 3 2 3 3 1 1 1 3 3 3 3 .
        DB      $0F,$AD,$57,$F0 ; . . 3 3 2 2 3 1 1 1 1 3 3 3 . .
        DB      $03,$EF,$5F,$C0 ; . . . 3 3 2 3 3 1 1 3 3 3 . . .
        DB      $00,$FF,$FF,$00 ; . . . . 3 3 3 3 3 3 3 3 . . . .
        DB      $00,$3F,$FC,$00 ; . . . . . 3 3 3 3 3 3 . . . . .
        DB      $00,$0F,$F0,$00 ; . . . . . . 3 3 3 3 . . . . . .

;*******************************************************************************
; PATTERN_391E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_391E:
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
; PATTERN_3930
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3930:
        DB      $02,$07 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $2F,$F8 ; . 2 3 3 3 3 2 .
        DB      $2F,$F8 ; . 2 3 3 3 3 2 .
        DB      $2A,$A8 ; . 2 2 2 2 2 2 .
        DB      $02,$80 ; . . . 2 2 . . .
        DB      $00,$00 ; . . . . . . . .

;*******************************************************************************
; PATTERN_3940
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3940:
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
; PATTERN_3952
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3952:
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
; PATTERN_3964
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3964:
        DB      $03,$04     ; Width, height
        DB      $00,$15,$03 ; . . . . . 1 1 1 . . . 3
        DB      $D7,$D7,$20 ; 3 1 1 3 3 1 1 3 . 2 . .
        DB      $D7,$D7,$0C ; 3 1 1 3 3 1 1 3 . . 3 .
        DB      $00,$15,$01 ; . . . . . 1 1 1 . . . 1

;*******************************************************************************
; PATTERN_3972
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3972:
        DB      $03,$04     ; Width, height
        DB      $00,$15,$02 ; . . . . . 1 1 1 . . . 2
        DB      $D7,$D7,$30 ; 3 1 1 3 3 1 1 3 . 3 . .
        DB      $D7,$D7,$08 ; 3 1 1 3 3 1 1 3 . . 2 .
        DB      $00,$15,$03 ; . . . . . 1 1 1 . . . 3

;*******************************************************************************
; PATTERN_3980
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3980:
        DB      $02,$02 ; Width, height
        DB      $00,$00 ; . . . . . . . .
        DB      $66,$66 ; 1 2 1 2 1 2 1 2

;*******************************************************************************
; PATTERN_3986
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3986:
        DB      $02,$02 ; Width, height
        DB      $BB,$BA ; 2 3 2 3 2 3 2 2
        DB      $BB,$BA ; 2 3 2 3 2 3 2 2

;*******************************************************************************
; PATTERN_398C
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_398C:
        DB      $02,$04 ; Width, height
        DB      $77,$77 ; 1 3 1 3 1 3 1 3
        DB      $40,$01 ; 1 . . . . . . 1
        DB      $40,$01 ; 1 . . . . . . 1
        DB      $77,$77 ; 1 3 1 3 1 3 1 3

;*******************************************************************************
; PATTERN_3996
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3996:
        DB      $02,$05 ; Width, height
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $66,$40 ; 1 2 1 2 1 . . .
        DB      $DD,$C0 ; 3 1 3 1 3 . . .
        DB      $66,$40 ; 1 2 1 2 1 . . .
        DB      $1D,$00 ; . 1 3 1 . . . .

;*******************************************************************************
; PATTERN_39A2
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39A2:
        DB      $02,$05 ; Width, height
        DB      $2E,$00 ; . 2 3 2 . . . .
        DB      $99,$80 ; 2 1 2 1 2 . . .
        DB      $EE,$C0 ; 3 2 3 2 3 . . .
        DB      $99,$80 ; 2 1 2 1 2 . . .
        DB      $2E,$00 ; . 2 3 2 . . . .

;*******************************************************************************
; PATTERN_39AE
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39AE:
        DB      $02,$05 ; Width, height
        DB      $04,$00 ; . . 1 . . . . .
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $7D,$00 ; 1 3 3 1 . . . .
        DB      $1D,$00 ; . 1 3 1 . . . .
        DB      $04,$00 ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_39BA
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39BA:
        DB      $02,$05 ; Width, height
        DB      $80,$80 ; 2 . . . 2 . . .
        DB      $22,$00 ; . 2 . 2 . . . .
        DB      $08,$00 ; . . 2 . . . . .
        DB      $22,$00 ; . 2 . 2 . . . .
        DB      $80,$80 ; 2 . . . 2 . . .

;*******************************************************************************
; PATTERN_39C6
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_39C6:
        DB      $01,$02 ; Width, height
        DB      $D0     ; 3 1 . .
        DB      $70     ; 1 3 . .

;*******************************************************************************
; PATTERN_39CA
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_39CA:
        DB      $01,$02 ; Width, height
        DB      $70     ; 1 3 . .
        DB      $D0     ; 3 1 . .

;*******************************************************************************
; PATTERN_39CE
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_39CE:
        DB      $01,$04 ; Width, height
        DB      $14     ; . 1 1 .
        DB      $BE     ; 2 3 3 2
        DB      $BE     ; 2 3 3 2
        DB      $14     ; . 1 1 .

;*******************************************************************************
; PATTERN_39D4
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_39D4:
        DB      $01,$04 ; Width, height
        DB      $28     ; . 2 2 .
        DB      $7D     ; 1 3 3 1
        DB      $7D     ; 1 3 3 1
        DB      $28     ; . 2 2 .

;*******************************************************************************
; PATTERN_39DA
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_39DA:
        DB      $02,$06 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $35,$C0 ; . 3 1 1 3 . . .
        DB      $EF,$B0 ; 3 2 3 3 2 3 . .
        DB      $EF,$B0 ; 3 2 3 3 2 3 . .
        DB      $35,$C0 ; . 3 1 1 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_39E8
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_39E8:
        DB      $02,$06 ; Width, height
        DB      $0F,$00 ; . . 3 3 . . . .
        DB      $3A,$C0 ; . 3 2 2 3 . . .
        DB      $DF,$70 ; 3 1 3 3 1 3 . .
        DB      $DF,$70 ; 3 1 3 3 1 3 . .
        DB      $3A,$C0 ; . 3 2 2 3 . . .
        DB      $0F,$00 ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_39F6
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_39F6:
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
; PATTERN_3A08
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3A08:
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
; PATTERN_3A1A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A1A:
        DB      $01,$04 ; Width, height
        DB      $3C     ; . 3 3 .
        DB      $EB     ; 3 2 2 3
        DB      $EB     ; 3 2 2 3
        DB      $3C     ; . 3 3 .

;*******************************************************************************
; PATTERN_3A20
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A20:
        DB      $02,$06 ; Width, height
        DB      $2A,$80 ; . 2 2 2 2 . . .
        DB      $4F,$10 ; 1 . 3 3 . 1 . .
        DB      $70,$D0 ; 1 3 . . 3 1 . .
        DB      $70,$D0 ; 1 3 . . 3 1 . .
        DB      $4F,$10 ; 1 . 3 3 . 1 . .
        DB      $2A,$80 ; . 2 2 2 2 . . .

; Pattern: 2 bytes per row, 8 rows.
PATTERN_3A2E:
        DB      $02,$08
        DB      $15,$54
        DB      $8F,$F2
        DB      $B2,$8E
        DB      $B4,$1E
        DB      $B4,$1E
        DB      $B2,$8E
        DB      $8F,$F2
        DB      $15,$54

;*******************************************************************************
; Diagnostic text with track and sector fields.
;*******************************************************************************

DISK_DIAGNOSTIC_TEXT:
        DB      " - TRACK=",$FF,$FF
        DB      " SECTOR=",$FF,$FF,$0D,$0A,$07,$00

; ROM fill bytes ($3A59–$3A7E).
ROM_FILL_3A59:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF

;*******************************************************************************
; Exact byte-for-byte duplicate of $2A7F-$2ECE, retained independently in the original image.
;*******************************************************************************
ROM_COPY_3A7F:
        DB      $7C,$FE,$55,$38,$04,$CB,$88,$18
        DB      $0A,$7C,$DD,$BE,$09,$28,$01,$0C
        DB      $22,$68,$4E,$DD,$CB,$00,$76,$DD
        DB      $CB,$00,$B6,$20,$02,$0D,$F8,$78
        DB      $A7,$28,$07,$FF,$5D,$0E,$2B,$DD
        DB      $77,$0A,$DD,$5E,$05,$DD,$56,$09
        DB      $DD,$7E,$0A,$01,$0C,$00,$21,$00
        DB      $37,$DD,$CB,$00,$66,$CA,$CF,$24
        DB      $D5,$FF,$5B,$FF,$2A,$E1,$19,$EB
        DB      $21,$10,$37,$C3,$CF,$24,$DD,$7E
        DB      $05,$FE,$10,$30,$09,$DD,$7E,$01
        DB      $E6,$F8,$DD,$77,$01,$C9,$DD,$CB
        DB      $00,$AE,$21,$13,$4F,$CB,$CE,$C9
        DB      $DD,$CB,$0C,$9E,$DD,$CB,$00,$6E
        DB      $C0,$DD,$CB,$00,$E6,$DD,$36,$0A
        DB      $08,$21,$40,$4F,$CB,$D6,$E1,$C9
        DB      $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
        DB      $FD,$FD,$FF,$FF,$01,$01,$03,$03
        DB      $00,$04,$00,$06,$07,$05,$00,$02
        DB      $01,$03,$FD,$21,$60,$4E,$79,$FD
        DB      $96,$05,$84,$BD,$D0,$78,$FD,$96
        DB      $09,$82,$BB,$D0,$FD,$CB,$0C,$DE
        DB      $C9,$21,$13,$4F,$7E,$A7,$C8,$1F
        DB      $38,$3F,$1F,$11,$40,$4F,$38,$2B
        DB      $1F,$38,$3F,$CB,$D6,$EB,$CB,$C6
        DB      $3E,$04,$32,$FF,$4F,$3E,$20,$D3
        DB      $0C,$21,$68,$01,$11,$00,$31,$0E
        DB      $13,$06,$04,$1A,$13,$77,$23,$10
        DB      $FA,$D5,$11,$24,$00,$19,$D1,$0D
        DB      $20,$EF,$C9,$36,$00,$EB,$CB,$CE
        DB      $21,$DE,$4F,$CB,$F6,$3E,$26,$18
        DB      $D1,$CB,$86,$CB,$D6,$11,$63,$7D
        DB      $18,$07,$CB,$96,$CB,$C6,$11,$7D
        DB      $63,$0E,$02,$28,$02,$0E,$06,$ED
        DB      $51,$0C,$ED,$59,$C9,$E5,$CB,$3B
        DB      $CB,$3B,$26,$00,$6A,$54,$29,$29
        DB      $29,$E5,$29,$29,$19,$D1,$19,$EB
        DB      $E1,$C9,$FF,$37,$00,$55,$08,$84
        DB      $2B,$4F,$3A,$F3,$4F,$3D,$C8,$FF
        DB      $37,$28,$55,$04,$84,$2D,$4F,$3D
        DB      $C8,$FF,$37,$50,$55,$0C,$84,$2F
        DB      $4F,$3D,$C8,$FF,$37,$78,$55,$04
        DB      $84,$31,$4F,$C9,$CD,$F8,$2B,$19
        DB      $79,$86,$27,$77,$23,$78,$8E,$27
        DB      $77,$21,$DE,$4F,$CB,$FE,$C9,$CD
        DB      $F8,$2B,$19,$01,$08,$C4,$11,$48
        DB      $01,$DD,$21,$0D,$02,$F3,$FF,$36
        DB      $C9,$21,$29,$4F,$3A,$26,$4F,$5F
        DB      $16,$00,$19,$C9,$3E,$5F,$D3,$01
        DB      $CD,$82,$2C,$FE,$F0,$3E,$04,$30
        DB      $2A,$FF,$77,$00,$47,$0F,$0F,$0F
        DB      $E6,$1F,$D6,$0A,$FE,$0D,$38,$E4
        DB      $78,$F6,$07,$D3,$01,$FF,$77,$00
        DB      $E6,$03,$4F,$47,$04,$3E,$08,$17
        DB      $10,$FD,$57,$A6,$20,$EF,$7A,$B6
        DB      $E6,$F0,$B1,$77,$E6,$0F,$FF,$5B
        DB      $97,$2C,$D9,$FF,$5B,$A1,$2C,$EB
        DB      $16,$01,$F3,$3E,$04,$D3,$19,$3E
        DB      $28,$D3,$0C,$0E,$08,$D9,$1A,$13
        DB      $D9,$CD,$8A,$2C,$37,$CB,$12,$0D
        DB      $20,$F3,$0E,$08,$D9,$1B,$1A,$D9
        DB      $CB,$1A,$CD,$8A,$2C,$0D,$20,$F4
        DB      $CD,$82,$2C,$FE,$04,$28,$06,$21
        DB      $D3,$2C,$C3,$D9,$2E,$21,$12,$4F
        DB      $CB,$EE,$C9,$21,$1F,$4F,$CD,$FB
        DB      $2B,$7E,$C9,$47,$72,$23,$72,$D5
        DB      $11,$27,$00,$19,$D1,$10,$F5,$C9
        DB      $CB,$2C,$C3,$2C,$BB,$2C,$B3,$2C
        DB      $AB,$2C,$EE,$05,$86,$04,$1E,$03
        DB      $06,$02,$26,$00,$02,$03,$04,$05
        DB      $06,$07,$09,$0A,$01,$02,$03,$04
        DB      $05,$06,$07,$08,$01,$01,$02,$03
        DB      $04,$05,$06,$07,$01,$01,$02,$02
        DB      $03,$03,$04,$04,$01,$01,$01,$01
        DB      $01,$02,$02,$02,$20,$2E,$07,$D8
        DB      $2C,$01,$06,$3F,$3F,$FF,$FF,$3F
        DB      $3F,$1E,$01,$18,$0A,$1E,$02,$18
        DB      $06,$1E,$03,$18,$02,$1E,$04,$3A
        DB      $26,$4F,$BB,$C0,$CB,$60,$C8,$3A
        DB      $12,$4F,$CB,$67,$C0,$FD,$21,$60
        DB      $4E,$FD,$CB,$00,$66,$C0,$DD,$21
        DB      $77,$4E,$06,$08,$11,$0A,$00,$DD
        DB      $CB,$00,$7E,$28,$05,$DD,$19,$10
        DB      $F6,$C9,$FD,$CB,$00,$6E,$C0,$21
        DB      $42,$4F,$CB,$CE,$FD,$7E,$0A,$F6
        DB      $80,$DD,$77,$00,$E6,$07,$FF,$5B
        DB      $40,$2D,$7B,$FD,$86,$05,$DD,$77
        DB      $01,$7A,$FD,$86,$09,$DD,$77,$02
        DB      $C9,$03,$FC,$0A,$FC,$0A,$03,$0A
        DB      $0A,$03,$0A,$FD,$0A,$FC,$03,$FC
        DB      $FC,$21,$77,$4E,$06,$08,$CD,$6E
        DB      $2D,$11,$0A,$00,$19,$10,$F7,$C9
        DB      $21,$7A,$4E,$06,$08,$CD,$C2,$2D
        DB      $11,$0A,$00,$19,$10,$F7,$C9,$7E
        DB      $E6,$E0,$FE,$80,$C0,$E5,$7E,$E6
        DB      $07,$5F,$16,$00,$E5,$21,$B2,$2D
        DB      $19,$19,$5E,$23,$56,$E1,$23,$7E
        DB      $83,$FE,$A0,$30,$22,$77,$5F,$23
        DB      $7E,$82,$FE,$08,$38,$19,$FE,$5B
        DB      $30,$15,$77,$57,$23,$E5,$CB,$66
        DB      $20,$03,$23,$23,$23,$CD,$F8,$24
        DB      $E1,$CB,$EE,$CB,$FE,$E1,$C9,$E1
        DB      $CB,$F6,$C9,$00,$FE,$02,$FE,$02
        DB      $00,$02,$02,$00,$02,$FE,$02,$FE
        DB      $00,$FE,$FE,$CB,$7E,$C8,$CB,$BE
        DB      $E5,$CB,$76,$CB,$B6,$C4,$EA,$2D
        DB      $E1,$CB,$6E,$C8,$7E,$EE,$70,$77
        DB      $E5,$DB,$08,$CD,$EA,$2D,$E1,$DB
        DB      $08,$A7,$C8,$E5,$DD,$E1,$DD,$CB
        DB      $FD,$EE,$C9,$CB,$66,$11,$03,$00
        DB      $28,$01,$19,$23,$7E,$D3,$0C,$23
        DB      $5E,$23,$56,$EB,$36,$80,$C9,$FD
        DB      $21,$77,$4E,$06,$08,$C5,$CD,$11
        DB      $2E,$C1,$11,$0A,$00,$FD,$19,$10
        DB      $F4,$C9,$FD,$46,$00,$CB,$78,$C8
        DB      $FD,$CB,$03,$7E,$C0,$CB,$70,$20
        DB      $28,$CB,$68,$C8,$FD,$7E,$01,$FE
        DB      $98,$38,$27,$21,$12,$4F,$CB,$6E
        DB      $20,$17,$FD,$7E,$02,$D6,$2F,$FE
        DB      $02,$30,$0E,$CB,$EE,$21,$41,$4F
        DB      $CB,$DE,$21,$D3,$2C,$F3,$CD,$D9
        DB      $2E,$FD,$36,$00,$00,$FD,$CB,$03
        DB      $FE,$C9,$CD,$FD,$21,$CD,$6E,$2E
        DB      $CD,$C5,$23,$CD,$6E,$2E,$CD,$80
        DB      $26,$CD,$6E,$2E,$CD,$24,$29,$CD
        DB      $6E,$2E,$FD,$CB,$00,$AE,$C9,$DD
        DB      $CB,$00,$7E,$C8,$18,$19,$FD,$21
        DB      $77,$4E,$D9,$06,$08,$11,$0A,$00
        DB      $D9,$CD,$89,$2E,$D9,$FD,$19,$10
        DB      $F7,$C9,$FD,$CB,$00,$7E,$C8,$79
        DB      $FD,$96,$01,$84,$BD,$D0,$78,$FD
        DB      $96,$02,$82,$BB,$D0,$FD,$CB,$00
        DB      $F6,$DD,$CB,$00,$EE,$C9,$7E,$A7
        DB      $CA,$AC,$2E,$35,$C9,$23,$CB,$7E
        DB      $C8,$CB,$BE,$E5,$CB,$76,$CB,$B6
        DB      $C4,$D0,$2E,$E1,$CB,$6E,$C8,$7E
        DB      $EE,$70,$77,$E5,$DB,$08,$CD,$D0
        DB      $2E,$E1,$DB,$08,$A7,$C8,$CB,$DE

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS_3ECF:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_3ED8
        ADD     HL,DE

NATIVE_3ED8:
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

NATIVE_3EF3:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_3EF7:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_3EF7
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_3EF3
        RET

;*******************************************************************************
; Repeated native relative-object implementation in upper ROM.
;*******************************************************************************

REPEATED_RELATIVE_OBJECT_CODE:
        LD      A,$01
        LD      ($4FD8),A
        LD      IX,$4EFC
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
        DW      $2FA6
        LD      B,A
        LD      IY,$4E60
        LD      A,(IX+$03)
        SUB     (IY+$05)
        LD      E,$00
        JR      NC,NATIVE_3F34
        ADD     A,B
        JR      C,NATIVE_3F34
        SET     0,E
        NEG     

NATIVE_3F34:
        LD      D,A
        CP      $16
        JR      NC,NATIVE_3F3B
        SET     2,E

NATIVE_3F3B:
        LD      A,(IX+$04)
        SUB     (IY+$09)
        JR      NC,NATIVE_3F4A
        ADD     A,B
        JR      C,NATIVE_3F4A
        SET     1,E
        NEG     

NATIVE_3F4A:
        CP      $16
        JR      NC,NATIVE_3F50
        SET     3,E

NATIVE_3F50:
        EX      AF,AF'
        LD      C,$80
        LD      A,E
        AND     $0C
        CP      $0C
        JR      NZ,NATIVE_3F5C
        SET     5,C

NATIVE_3F5C:
        EX      AF,AF'
        SRL     B
        CP      D
        JR      C,NATIVE_3F81
        SET     4,C
        LD      A,(IX+$04)
        BIT     1,E
        JR      Z,NATIVE_3F71
        ADD     A,B
        ADD     A,B
        ADD     A,$02
        JR      NATIVE_3F79

NATIVE_3F71:
        SUB     $0A
        BIT     5,C
        JR      Z,NATIVE_3F79
        SUB     $08

NATIVE_3F79:
        LD      D,A
        LD      A,(IX+$03)
        ADD     A,B
        LD      E,A
        JR      NATIVE_3F9C

NATIVE_3F81:
        LD      A,(IX+$03)
        BIT     0,E
        JR      Z,NATIVE_3F8E
        ADD     A,B
        ADD     A,B
        ADD     A,$06
        JR      NATIVE_3F96

NATIVE_3F8E:
        SUB     $0E
        BIT     5,C
        JR      Z,NATIVE_3F96
        SUB     $08

NATIVE_3F96:
        LD      E,A
        LD      A,(IX+$04)
        ADD     A,B
        LD      D,A

NATIVE_3F9C:
        LD      HL,$4F0D
        PUSH    HL
        CALL    $24F8
        POP     HL
        LD      (HL),C
        RET     

;*******************************************************************************
; Exact byte-for-byte duplicate of $2FA6-$2FFF, retained independently in the original image.
;*******************************************************************************
ROM_COPY_3FA6:
        DB      $02,$04,$06,$08,$7E,$E6,$07,$CA
        DB      $B1,$2F,$34,$CB,$5E,$CB,$9E,$20
        DB      $15,$CB,$7E,$C8,$7E,$EE,$81,$77
        DB      $DB,$08,$E5,$CD,$CC,$2F,$E1,$DB
        DB      $08,$A7,$C8,$CB,$F6,$C9,$CB,$66
        DB      $28,$15,$11,$0E,$30,$CB,$6E,$3E
        DB      $08,$28,$02,$3E,$10,$D9,$47,$D9
        DB      $0E,$27,$3E,$01,$C3,$F8,$2F,$11
        DB      $06,$30,$CB,$6E,$0E,$26,$3E,$02
        DB      $28,$04,$0E,$24,$3E,$04,$D9,$06
        DB      $02,$D9,$08,$23,$7E,$D3,$0C,$23
        DB      $7E,$23
