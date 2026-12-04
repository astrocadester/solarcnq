;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE  CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3472
; Original   : solarcnqp.bin — SHA-1 99139da1e5b8a52251033de6902b537d3f9ab6bc
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0004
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
SND_MODULATOR_1                   EQU $08
SND_MODULATOR_2                   EQU $09
SND_AUX_COUNTDOWN                 EQU $0A
SND_YIELD                         EQU $0B
SND_END                           EQU $0C
SND_JUMP                          EQU $0D

        ORG $2000

; ===========================================================================
; Cartridge startup metadata and restart vectors
; ===========================================================================

CART_HEADER:
        DB $55,$18,$02,$8B,$20,$1C,$20

RST08_VECTOR:
        JP $0000
RST10_VECTOR:
        JP $0000
RST18_VECTOR:
        JP $0000
RST20_VECTOR:
        JP $0000
RST28_VECTOR:
        JP $0000
RST30_VECTOR:
        JP $0000

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:
        DB $00,$95,$20,$FF,$1B,$00,$4F,$B0,$00,$00,$FF,$4B,$8B,$20,$79,$20 ; $2019
        DB $3E,$80,$18,$02,$3E,$40,$32,$33,$4F,$FF,$4D,$6C,$20,$01,$F3,$4F ; $2029
        DB $3A,$F3,$4F,$47,$3D,$FE,$04,$30,$F0,$21,$27,$4F,$36,$07,$23,$10 ; $2039
        DB $FB,$FF,$17,$B8,$00,$08,$F3,$3E,$1A,$D3,$0D,$3E,$20,$ED,$47,$C3 ; $2049
        DB $06,$21,$45,$41,$53,$59,$00,$4D,$45,$44,$49,$55,$4D,$00,$48,$41 ; $2059
        DB $52,$44,$00,$23,$20,$4F,$46,$20,$50,$4C,$41,$59,$45,$52,$53,$00 ; $2069
        DB $7F,$20,$5B,$20,$29,$20,$85,$20,$60,$20,$32,$20,$00,$00,$67,$20 ; $2079
        DB $2D,$20,$43,$4F,$4E,$51,$55,$45,$52,$45,$52,$00,$F5,$C5,$D5,$E5 ; $2089
        DB $DD,$E5,$FD,$E5,$08,$F5,$D9,$C5,$D5,$E5,$CD,$B6,$20,$E1,$D1,$C1 ; $2099
        DB $D9,$F1,$08,$FD,$E1,$DD,$E1,$E1,$D1,$C1,$F1,$FB,$C9,$3A,$FF,$4F ; $20A9
        DB $F6,$40,$00,$00,$21,$6B,$4E,$CD,$A5,$2E,$CD,$5F,$2D,$3A,$EB,$4F ; $20B9
        DB $1F,$38,$15,$21,$DE,$4E,$CD,$A5,$2E,$21,$F0,$4E,$CD,$A5,$2E,$21 ; $20C9
        DB $0D,$4F,$CD,$AA,$2F,$C3,$F0,$20,$CD,$30,$2B,$21,$CD,$4E,$CD,$A5 ; $20D9
        DB $2E,$21,$01,$4F,$CD,$A5,$2E,$CD,$50,$2D,$CD,$06,$34,$3A,$FF,$4F ; $20E9
        DB $00,$00,$C3,$00,$02,$63,$7D,$F4,$00,$63,$7D,$F4,$00,$FF,$07,$BD ; $20F9
        DB $26,$FB,$CD,$FE,$2D,$FF,$43,$2A,$21,$FF,$45,$69,$24,$CD,$F5,$29 ; $2109
        DB $CD,$03,$34,$CD,$46,$28,$CD,$2E,$21,$CD,$C0,$22,$CD,$95,$25,$18 ; $2119
        DB $E0,$00,$00,$00,$00,$CD,$1A,$22,$47,$CB,$78,$C8,$DD,$4E,$07,$CB ; $2129
        DB $79,$C0,$CB,$70,$C2,$B8,$21,$CB,$68,$C2,$D2,$21,$CB,$59,$C2,$D2 ; $2139
        DB $21,$0E,$00,$2A,$C9,$4E,$CD,$07,$25,$E5,$78,$E6,$0F,$FF,$5B,$2A ; $2149
        DB $22,$E6,$03,$FF,$5D,$42,$22,$E1,$19,$BC,$38,$64,$DD,$BE,$03,$28 ; $2159
        DB $01,$0C,$22,$C9,$4E,$2A,$CB,$4E,$CD,$0E,$25,$E5,$78,$E6,$03,$CB ; $2169
        DB $60,$28,$02,$F6,$04,$FF,$5B,$32,$22,$E6,$03,$FF,$5D,$BC,$22,$E1 ; $2179
        DB $19,$BC,$38,$3C,$7C,$FE,$09,$38,$37,$DD,$BE,$05,$28,$01,$0C,$22 ; $2189
        DB $CB,$4E,$0D,$F8,$DD,$5E,$03,$DD,$56,$05,$78,$E6,$03,$01,$07,$00 ; $2199
        DB $DD,$CB,$00,$76,$21,$20,$37,$28,$03,$21,$28,$37,$C3,$CF,$24,$DD ; $21A9
        DB $CB,$07,$9E,$DD,$36,$06,$03,$DD,$34,$00,$DD,$CB,$00,$56,$28,$D4 ; $21B9
        DB $DD,$36,$00,$00,$DD,$CB,$07,$FE,$C9,$78,$E6,$03,$47,$C5,$CD,$FD ; $21C9
        DB $21,$CD,$75,$2E,$CD,$0F,$22,$CD,$19,$2B,$C1,$78,$FF,$5D,$4E,$22 ; $21D9
        DB $4F,$04,$AF,$37,$17,$10,$FD,$DD,$B6,$01,$DD,$77,$01,$DD,$36,$00 ; $21E9
        DB $C0,$C3,$D3,$2B,$CD,$1A,$22,$E6,$03,$FF,$5B,$46,$22,$62,$6B,$DD ; $21F9
        DB $4E,$03,$DD,$46,$05,$C9,$CD,$1A,$22,$E6,$03,$FF,$5B,$22,$22,$18 ; $2209
        DB $EC,$DD,$21,$C7,$4E,$DD,$7E,$00,$C9,$0F,$09,$13,$09,$17,$09,$19 ; $2219
        DB $09,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$80,$00,$40,$00,$20 ; $2229
        DB $00,$00,$FF,$80,$FF,$C0,$FF,$E0,$FF,$9C,$98,$94,$90,$08,$05,$0C ; $2239
        DB $09,$10,$0D,$14,$11,$04,$03,$02,$01,$21,$11,$4F,$CB,$C6,$DD,$21 ; $2249
        DB $C7,$4E,$DD,$CB,$00,$7E,$C2,$D9,$23,$DD,$7E,$01,$FE,$0F,$D2,$D9 ; $2259
        DB $23,$21,$41,$4F,$CB,$CE,$5F,$FF,$77,$00,$E6,$03,$57,$3C,$47,$AF ; $2269
        DB $37,$17,$10,$FD,$A3,$20,$F0,$3A,$69,$4E,$FE,$2E,$3E,$09,$30,$07 ; $2279
        DB $7A,$FF,$5D,$BC,$22,$CB,$E2,$DD,$77,$05,$FF,$77,$8C,$DD,$77,$03 ; $2289
        DB $CD,$B4,$22,$41,$3A,$65,$4E,$CD,$B4,$22,$79,$B8,$3E,$80,$28,$06 ; $2299
        DB $CB,$DF,$38,$02,$EE,$0C,$B2,$DD,$77,$00,$C9,$0E,$FF,$0C,$D6,$32 ; $22A9
        DB $30,$FB,$C9,$58,$54,$50,$4C,$DD,$21,$EA,$4E,$DD,$4E,$07,$CB,$79 ; $22B9
        DB $C0,$DD,$46,$00,$CB,$78,$C8,$CB,$70,$C2,$80,$23,$CB,$68,$C2,$9B ; $22C9
        DB $23,$CB,$59,$C2,$9B,$23,$0E,$00,$FD,$21,$60,$4E,$D9,$FD,$7E,$05 ; $22D9
        DB $DD,$96,$03,$30,$02,$ED,$44,$57,$FD,$7E,$09,$DD,$96,$05,$30,$02 ; $22E9
        DB $ED,$44,$67,$2E,$40,$5D,$CB,$3C,$28,$0C,$CB,$3A,$20,$F8,$CB,$3D ; $22F9
        DB $CB,$3C,$20,$FA,$18,$06,$CB,$3B,$CB,$3A,$20,$FA,$E5,$D9,$D1,$2A ; $2309
        DB $EC,$4E,$FD,$7E,$05,$94,$DC,$BD,$23,$C6,$04,$FE,$08,$38,$0F,$19 ; $2319
        DB $7C,$FE,$A0,$30,$64,$DD,$BE,$03,$28,$01,$0C,$22,$EC,$4E,$D9,$D5 ; $2329
        DB $D9,$D1,$2A,$EE,$4E,$FD,$7E,$09,$94,$DC,$BD,$23,$C6,$02,$FE,$04 ; $2339
        DB $38,$13,$19,$7C,$FE,$08,$38,$41,$FE,$57,$30,$3D,$DD,$BE,$05,$28 ; $2349
        DB $01,$0C,$22,$EE,$4E,$0D,$F8,$CD,$0B,$29,$DD,$7E,$00,$E6,$03,$DD ; $2359
        DB $5E,$03,$DD,$56,$05,$01,$07,$00,$DD,$CB,$00,$76,$21,$40,$37,$28 ; $2369
        DB $03,$21,$48,$37,$C3,$CF,$24,$DD,$CB,$07,$9E,$DD,$36,$06,$04,$DD ; $2379
        DB $34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$07 ; $2389
        DB $FE,$C9,$DD,$34,$01,$21,$40,$4F,$CB,$E6,$CD,$19,$29,$CD,$C5,$23 ; $2399
        DB $CD,$75,$2E,$11,$10,$09,$CD,$C8,$23,$CD,$19,$2B,$01,$06,$00,$CD ; $23A9
        DB $D3,$2B,$18,$A6,$7A,$2F,$57,$7B,$2F,$5F,$13,$C9,$11,$09,$07,$DD ; $23B9
        DB $21,$EA,$4E,$62,$6B,$DD,$4E,$03,$DD,$46,$05,$C9,$AF,$32,$11,$4F ; $23C9
        DB $3A,$11,$4F,$FE,$0F,$C8,$3A,$12,$4F,$CB,$6F,$28,$20,$3A,$EB,$4E ; $23D9
        DB $FE,$04,$38,$19,$3A,$C8,$4E,$FE,$0F,$20,$12,$3A,$FD,$4E,$FE,$04 ; $23E9
        DB $38,$0B,$21,$12,$4F,$CB,$E6,$3E,$02,$32,$D9,$4F,$C9,$FF,$77,$00 ; $23F9
        DB $E6,$03,$3C,$32,$D6,$4F,$3A,$60,$4E,$E6,$B0,$FE,$80,$C0,$FF,$77 ; $2409
        DB $00,$E6,$03,$FF,$5B,$22,$24,$EB,$E9,$5B,$25,$2A,$24,$1A,$28,$52 ; $2419
        DB $22,$21,$11,$4F,$CB,$CE,$DD,$21,$EA,$4E,$DD,$CB,$00,$7E,$C2,$D9 ; $2429
        DB $23,$DD,$7E,$01,$FE,$04,$D2,$D9,$23,$CD,$82,$2C,$E6,$0F,$FF,$5B ; $2439
        DB $61,$24,$FF,$77,$00,$A3,$82,$DD,$77,$05,$DD,$36,$03,$93,$DD,$36 ; $2449
        DB $00,$80,$21,$40,$4F,$CB,$DE,$C9,$0F,$25,$0F,$24,$1F,$13,$3F,$0C ; $2459
        DB $54,$E0,$2C,$55,$A1,$24,$56,$E4,$2C,$57,$A5,$24,$58,$E8,$2C,$59 ; $2469
        DB $A9,$24,$5A,$EC,$2C,$5B,$AD,$24,$4F,$03,$2C,$50,$E6,$2B,$51,$9D ; $2479
        DB $24,$41,$BD,$24,$06,$06,$21,$42,$D5,$23,$43,$35,$29,$45,$C3,$24 ; $2489
        DB $44,$03,$2F,$C0,$FF,$11,$FF,$C9,$1E,$01,$18,$0A,$1E,$02,$18,$06 ; $2499
        DB $1E,$03,$18,$02,$1E,$04,$3A,$26,$4F,$BB,$C0,$21,$61,$4E,$7E,$E6 ; $24A9
        DB $F0,$B0,$77,$C9,$21,$13,$4F,$CB,$CE,$C9,$21,$33,$4F,$CB,$EE,$21 ; $24B9
        DB $24,$4F,$34,$C3,$06,$21,$E5,$FD,$E1,$DD,$E5,$E1,$09,$E5,$CB,$66 ; $24C9
        DB $20,$03,$0E,$05,$09,$E5,$FD,$E5,$E1,$4F,$09,$09,$E3,$CD,$F8,$24 ; $24D9
        DB $E3,$5E,$23,$56,$E1,$23,$73,$23,$72,$E1,$CB,$EE,$CB,$FE,$C9,$7B ; $24E9
        DB $E6,$03,$F6,$20,$23,$77,$CD,$94,$2B,$23,$73,$23,$72,$C9,$7C,$D9 ; $24F9
        DB $21,$42,$25,$18,$12,$7C,$D9,$21,$55,$25,$D6,$2E,$38,$07,$CD,$25 ; $2509
        DB $25,$A7,$ED,$52,$C9,$ED,$44,$CD,$25,$25,$19,$C9,$0F,$0F,$0F,$E6 ; $2519
        DB $1F,$FF,$5C,$5F,$16,$00,$D5,$CD,$82,$2C,$D1,$E6,$0F,$3C,$21,$00 ; $2529
        DB $00,$19,$3D,$20,$FC,$E5,$D9,$D1,$C9,$03,$03,$03,$03,$04,$04,$04 ; $2539
        DB $04,$05,$05,$06,$07,$08,$09,$0A,$0C,$10,$15,$20,$00,$02,$02,$02 ; $2549
        DB $02,$02,$21,$11,$4F,$CB,$D6,$DD,$21,$FC,$4E,$DD,$CB,$00,$7E,$C2 ; $2559
        DB $D9,$23,$DD,$7E,$01,$FE,$04,$D2,$D9,$23,$21,$42,$4F,$CB,$E6,$FF ; $2569
        DB $77,$00,$E6,$3F,$C6,$0C,$47,$D6,$58,$FE,$08,$78,$30,$02,$C6,$08 ; $2579
        DB $DD,$77,$04,$DD,$36,$03,$93,$DD,$36,$00,$80,$C9,$CD,$A1,$26,$47 ; $2589
        DB $DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8,$CB,$70,$C2,$46,$26,$CB,$68 ; $2599
        DB $C2,$61,$26,$CB,$59,$C2,$61,$26,$E6,$0C,$57,$DD,$7E,$04,$FE,$2E ; $25A9
        DB $38,$04,$D6,$5C,$ED,$44,$D6,$12,$1E,$77,$38,$0E,$D6,$06,$1E,$57 ; $25B9
        DB $38,$08,$D6,$06,$1E,$37,$38,$02,$1E,$17,$DD,$7E,$03,$BB,$30,$02 ; $25C9
        DB $CB,$E0,$CB,$60,$20,$14,$16,$0C,$FE,$38,$38,$0E,$16,$08,$FE,$58 ; $25D9
        DB $38,$08,$16,$04,$FE,$78,$38,$02,$16,$00,$78,$E6,$F3,$B2,$DD,$77 ; $25E9
        DB $00,$1F,$1F,$E6,$03,$FF,$5D,$B9,$26,$CB,$60,$28,$02,$ED,$44,$5F ; $25F9
        DB $17,$16,$00,$30,$01,$15,$2A,$FE,$4E,$19,$7C,$CB,$60,$16,$94,$28 ; $2609
        DB $02,$16,$90,$BA,$30,$39,$DD,$BE,$03,$22,$FE,$4E,$C8,$CD,$0B,$29 ; $2619
        DB $DD,$7E,$00,$E6,$0F,$DD,$5E,$03,$DD,$56,$04,$01,$06,$00,$DD,$CB ; $2629
        DB $00,$76,$21,$50,$37,$28,$03,$21,$70,$37,$C3,$CF,$24,$DD,$CB,$06 ; $2639
        DB $9E,$DD,$36,$05,$04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD ; $2649
        DB $36,$00,$00,$DD,$CB,$06,$FE,$C9,$DD,$34,$01,$21,$41,$4F,$CB,$E6 ; $2659
        DB $CD,$19,$29,$CD,$80,$26,$CD,$75,$2E,$CD,$94,$26,$CD,$19,$2B,$01 ; $2669
        DB $07,$00,$CD,$D3,$2B,$18,$A9,$CD,$A1,$26,$1F,$1F,$E6,$03,$FF,$5B ; $2679
        DB $B1,$26,$62,$6B,$DD,$4E,$03,$DD,$46,$04,$C9,$CD,$A1,$26,$1F,$1F ; $2689
        DB $E6,$03,$FF,$5B,$A9,$26,$18,$EA,$DD,$21,$FC,$4E,$DD,$7E,$00,$C9 ; $2699
        DB $0D,$09,$0F,$09,$11,$09,$13,$09,$06,$03,$08,$05,$0A,$07,$0C,$09 ; $26A9
        DB $F8,$F0,$E8,$E0,$19,$FE,$20,$05,$66,$27,$05,$16,$27,$05,$99,$27 ; $26B9
        DB $35,$23,$00,$4C,$F8,$27,$05,$BD,$27,$35,$0A,$36,$54,$EB,$27,$05 ; $26C9
        DB $A9,$2B,$7B,$01,$42,$4F,$05,$CA,$27,$05,$66,$27,$35,$1E,$0C,$D4 ; $26D9
        DB $F5,$27,$05,$A9,$2B,$7B,$01,$41,$4F,$05,$CE,$27,$05,$66,$27,$7B ; $26E9
        DB $80,$DE,$4F,$37,$40,$00,$04,$01,$26,$4F,$7B,$08,$13,$4F,$05,$B9 ; $26F9
        DB $29,$05,$83,$29,$7B,$01,$D6,$4F,$7B,$01,$D8,$4F,$08,$21,$33,$4F ; $2709
        DB $CB,$6E,$C8,$21,$24,$4F,$7E,$FE,$05,$20,$02,$36,$00,$21,$40,$4F ; $2719
        DB $CB,$EE,$FE,$05,$20,$10,$FF,$35,$20,$48,$04,$0D,$28,$08,$21,$26 ; $2729
        DB $4F,$CD,$FB,$2B,$34,$08,$FF,$5B,$6F,$27,$EB,$0E,$4C,$11,$1C,$28 ; $2739
        DB $FF,$34,$FF,$5B,$79,$27,$42,$4B,$CD,$D3,$2B,$FF,$35,$04,$00,$88 ; $2749
        DB $02,$28,$FF,$35,$4C,$28,$4C,$08,$28,$FF,$05,$D2,$27,$F3,$FF,$1B ; $2759
        DB $00,$40,$14,$0F,$00,$C3,$00,$34,$85,$27,$89,$27,$8D,$27,$91,$27 ; $2769
        DB $95,$27,$50,$00,$00,$01,$00,$02,$00,$03,$00,$05,$20,$35,$30,$00 ; $2779
        DB $31,$30,$30,$00,$32,$30,$30,$00,$33,$30,$30,$00,$35,$30,$30,$00 ; $2789
        DB $21,$33,$4F,$CB,$6E,$CB,$AE,$C0,$06,$04,$3A,$F3,$4F,$3C,$4F,$21 ; $2799
        DB $26,$4F,$7E,$3C,$B9,$38,$02,$3E,$01,$77,$CD,$FB,$2B,$7E,$A7,$C0 ; $27A9
        DB $10,$E8,$FF,$78,$0E,$48,$11,$48,$19,$3A,$26,$4F,$F6,$30,$FF,$32 ; $27B9
        DB $C9,$16,$60,$18,$06,$16,$34,$18,$02,$16,$40,$FF,$51,$02,$D5,$CD ; $27C9
        DB $03,$34,$D1,$3A,$26,$4F,$C6,$0F,$4F,$ED,$78,$CB,$67,$C0,$15,$20 ; $27D9
        DB $EA,$C9,$47,$45,$54,$20,$52,$45,$41,$44,$59,$00,$47,$4F,$00,$50 ; $27E9
        DB $4C,$41,$59,$45,$52,$00,$55,$50,$00,$42,$4F,$4E,$55,$53,$00,$20 ; $27F9
        DB $50,$54,$53,$00,$45,$58,$54,$52,$41,$20,$50,$4C,$41,$59,$45,$52 ; $2809
        DB $00,$21,$11,$4F,$CB,$DE,$DD,$21,$D9,$4E,$DD,$CB,$00,$7E,$C2,$D9 ; $2819
        DB $23,$3A,$12,$4F,$CB,$6F,$C2,$D9,$23,$21,$42,$4F,$CB,$D6,$DD,$36 ; $2829
        DB $04,$2E,$DD,$36,$02,$8C,$DD,$36,$00,$80,$C3,$35,$29,$DD,$21,$D9 ; $2839
        DB $4E,$DD,$4E,$06,$CB,$79,$C0,$DD,$46,$00,$CB,$78,$C8,$CB,$70,$C2 ; $2849
        DB $CE,$28,$CB,$68,$C2,$E9,$28,$CB,$59,$C2,$E9,$28,$0E,$00,$2A,$DA ; $2859
        DB $4E,$CD,$07,$25,$11,$40,$FF,$19,$7C,$FE,$A0,$30,$6A,$DD,$BE,$02 ; $2869
        DB $28,$01,$0C,$22,$DA,$4E,$2A,$DC,$4E,$CD,$0E,$25,$DD,$7E,$00,$E6 ; $2879
        DB $0C,$11,$00,$00,$28,$0A,$11,$C0,$FF,$D6,$04,$28,$03,$11,$40,$00 ; $2889
        DB $19,$7C,$FE,$08,$38,$41,$FE,$58,$30,$3D,$DD,$BE,$04,$28,$01,$0C ; $2899
        DB $22,$DC,$4E,$0D,$F8,$CD,$0B,$29,$DD,$7E,$00,$E6,$03,$DD,$5E,$02 ; $28A9
        DB $DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76,$21,$30,$37,$28,$03,$21 ; $28B9
        DB $38,$37,$C3,$CF,$24,$DD,$CB,$06,$9E,$DD,$36,$05,$04,$DD,$34,$00 ; $28C9
        DB $DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$06,$FE,$C9 ; $28D9
        DB $21,$42,$4F,$CB,$DE,$CD,$19,$29,$CD,$24,$29,$CD,$75,$2E,$21,$13 ; $28E9
        DB $09,$11,$0F,$09,$CD,$2A,$29,$CD,$19,$2B,$01,$05,$00,$CD,$D3,$2B ; $28F9
        DB $18,$A6,$78,$E6,$FC,$4F,$78,$3C,$E6,$03,$B1,$DD,$77,$00,$47,$C9 ; $2909
        DB $DD,$7E,$00,$E6,$F0,$F6,$40,$DD,$77,$00,$C9,$21,$0C,$09,$11,$08 ; $2919
        DB $05,$DD,$21,$D9,$4E,$DD,$4E,$02,$DD,$46,$04,$C9,$FD,$21,$60,$4E ; $2929
        DB $FD,$7E,$00,$E6,$90,$FE,$80,$C0,$DD,$21,$D9,$4E,$DD,$CB,$00,$7E ; $2939
        DB $C8,$21,$12,$4F,$CB,$6E,$C0,$FF,$77,$00,$E6,$01,$3C,$32,$D7,$4F ; $2949
        DB $0E,$00,$FD,$7E,$05,$DD,$BE,$02,$30,$16,$FD,$7E,$09,$DD,$96,$04 ; $2959
        DB $F5,$D1,$C6,$03,$FE,$06,$38,$08,$CB,$7B,$0E,$04,$20,$02,$0E,$08 ; $2969
        DB $DD,$7E,$00,$E6,$F3,$B1,$DD,$77,$00,$C9,$21,$26,$4F,$CD,$FB,$2B ; $2979
        DB $7E,$3D,$C8,$FE,$0D,$38,$02,$3E,$0C,$47,$F3,$3E,$20,$D3,$0C,$21 ; $2989
        DB $AD,$29,$5E,$23,$16,$00,$E5,$EB,$C5,$11,$78,$37,$CD,$E6,$2E,$C1 ; $2999
        DB $E1,$10,$EF,$C9,$04,$06,$08,$0A,$0C,$0E,$18,$1A,$1C,$1E,$20,$22 ; $29A9
        DB $DD,$21,$60,$4E,$DD,$36,$00,$E0,$DD,$36,$03,$01,$DD,$36,$05,$04 ; $29B9
        DB $DD,$36,$07,$01,$DD,$36,$09,$0F,$DD,$36,$0A,$02,$C9,$DD,$36,$0B ; $29C9
        DB $08,$DD,$35,$0A,$F2,$A9,$2A,$DD,$36,$00,$00,$DD,$CB,$0C,$FE,$3E ; $29D9
        DB $02,$32,$DA,$4F,$21,$26,$4F,$CD,$FB,$2B,$35,$C9,$DD,$21,$60,$4E ; $29E9
        DB $DD,$CB,$0C,$7E,$C0,$DD,$CB,$00,$7E,$C8,$DD,$CB,$00,$66,$20,$CD ; $29F9
        DB $DD,$CB,$0C,$5E,$C4,$E7,$2A,$DD,$CB,$00,$6E,$C4,$CD,$2A,$DD,$7E ; $2A09
        DB $01,$E6,$0F,$47,$0E,$00,$2A,$64,$4E,$7C,$FE,$08,$38,$07,$DD,$CB ; $2A19
        DB $00,$6E,$CC,$07,$25,$ED,$5B,$62,$4E,$CB,$50,$28,$08,$ED,$52,$30 ; $2A29
        DB $12,$CB,$90,$18,$18,$CB,$58,$28,$01,$19,$7C,$FE,$98,$38,$04,$CB ; $2A39
        DB $98,$18,$0A,$7C,$DD,$BE,$05,$28,$01,$0C,$22,$64,$4E,$2A,$68,$4E ; $2A49
        DB $DD,$7E,$05,$FE,$08,$38,$07,$DD,$CB,$00,$6E,$CC,$0E,$25,$ED,$5B ; $2A59
        DB $66,$4E,$CB,$40,$28,$0B,$ED,$52,$7C,$FE,$08,$30,$12,$CB,$80,$18 ; $2A69
        DB $18,$CB,$48,$28,$0A,$19,$7C,$FE,$55,$38,$04,$CB,$88,$18,$0A,$7C ; $2A79
        DB $DD,$BE,$09,$28,$01,$0C,$22,$68,$4E,$DD,$CB,$00,$76,$DD,$CB,$00 ; $2A89
        DB $B6,$20,$02,$0D,$F8,$78,$A7,$28,$07,$FF,$5D,$0E,$2B,$DD,$77,$0A ; $2A99
        DB $DD,$5E,$05,$DD,$56,$09,$DD,$7E,$0A,$01,$0C,$00,$21,$00,$37,$DD ; $2AA9
        DB $CB,$00,$66,$CA,$CF,$24,$D5,$FF,$5B,$FF,$2A,$E1,$19,$EB,$21,$10 ; $2AB9
        DB $37,$C3,$CF,$24,$DD,$7E,$05,$FE,$10,$30,$09,$DD,$7E,$01,$E6,$F8 ; $2AC9
        DB $DD,$77,$01,$C9,$DD,$CB,$00,$AE,$21,$13,$4F,$CB,$CE,$C9,$DD,$CB ; $2AD9
        DB $0C,$9E,$DD,$CB,$00,$6E,$C0,$DD,$CB,$00,$E6,$DD,$36,$0A,$08,$21 ; $2AE9
        DB $40,$4F,$CB,$D6,$E1,$C9,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; $2AF9
        DB $FF,$FF,$01,$01,$03,$03,$00,$04,$00,$06,$07,$05,$00,$02,$01,$03 ; $2B09
        DB $FD,$21,$60,$4E,$79,$FD,$96,$05,$84,$BD,$D0,$78,$FD,$96,$09,$82 ; $2B19
        DB $BB,$D0,$FD,$CB,$0C,$DE,$C9,$21,$13,$4F,$7E,$A7,$C8,$1F,$38,$3F ; $2B29
        DB $1F,$11,$40,$4F,$38,$2B,$1F,$38,$3F,$CB,$D6,$EB,$CB,$C6,$3E,$04 ; $2B39
        DB $32,$FF,$4F,$3E,$20,$D3,$0C,$21,$68,$01,$11,$00,$31,$0E,$13,$06 ; $2B49
        DB $04,$1A,$13,$77,$23,$10,$FA,$D5,$11,$24,$00,$19,$D1,$0D,$20,$EF ; $2B59
        DB $C9,$36,$00,$EB,$CB,$CE,$21,$DE,$4F,$CB,$F6,$3E,$26,$18,$D1,$CB ; $2B69
        DB $86,$CB,$D6,$11,$63,$7D,$18,$07,$CB,$96,$CB,$C6,$11,$7D,$63,$0E ; $2B79
        DB $02,$28,$02,$0E,$06,$ED,$51,$0C,$ED,$59,$C9,$E5,$CB,$3B,$CB,$3B ; $2B89
        DB $26,$00,$6A,$54,$29,$29,$29,$E5,$29,$29,$19,$D1,$19,$EB,$E1,$C9 ; $2B99
        DB $FF,$37,$00,$55,$08,$84,$2B,$4F,$3A,$F3,$4F,$3D,$C8,$FF,$37,$28 ; $2BA9
        DB $55,$04,$84,$2D,$4F,$3D,$C8,$FF,$37,$50,$55,$0C,$84,$2F,$4F,$3D ; $2BB9
        DB $C8,$FF,$37,$78,$55,$04,$84,$31,$4F,$C9,$CD,$F8,$2B,$19,$79,$86 ; $2BC9
        DB $27,$77,$23,$78,$8E,$27,$77,$21,$DE,$4F,$CB,$FE,$C9,$CD,$F8,$2B ; $2BD9
        DB $19,$01,$08,$C4,$11,$48,$01,$DD,$21,$0D,$02,$F3,$FF,$36,$C9,$21 ; $2BE9
        DB $29,$4F,$3A,$26,$4F,$5F,$16,$00,$19,$C9,$3E,$5F,$D3,$01,$CD,$82 ; $2BF9
        DB $2C,$FE,$F0,$3E,$04,$30,$2A,$FF,$77,$00,$47,$0F,$0F,$0F,$E6,$1F ; $2C09
        DB $D6,$0A,$FE,$0D,$38,$E4,$78,$F6,$07,$D3,$01,$FF,$77,$00,$E6,$03 ; $2C19
        DB $4F,$47,$04,$3E,$08,$17,$10,$FD,$57,$A6,$20,$EF,$7A,$B6,$E6,$F0 ; $2C29
        DB $B1,$77,$E6,$0F,$FF,$5B,$97,$2C,$D9,$FF,$5B,$A1,$2C,$EB,$16,$01 ; $2C39
        DB $F3,$3E,$04,$D3,$19,$3E,$28,$D3,$0C,$0E,$08,$D9,$1A,$13,$D9,$CD ; $2C49
        DB $8A,$2C,$37,$CB,$12,$0D,$20,$F3,$0E,$08,$D9,$1B,$1A,$D9,$CB,$1A ; $2C59
        DB $CD,$8A,$2C,$0D,$20,$F4,$CD,$82,$2C,$FE,$04,$28,$06,$21,$D3,$2C ; $2C69
        DB $C3,$D9,$2E,$21,$12,$4F,$CB,$EE,$C9,$21,$1F,$4F,$CD,$FB,$2B,$7E ; $2C79
        DB $C9,$47,$72,$23,$72,$D5,$11,$27,$00,$19,$D1,$10,$F5,$C9,$CB,$2C ; $2C89
        DB $C3,$2C,$BB,$2C,$B3,$2C,$AB,$2C,$EE,$05,$86,$04,$1E,$03,$06,$02 ; $2C99
        DB $26,$00,$02,$03,$04,$05,$06,$07,$09,$0A,$01,$02,$03,$04,$05,$06 ; $2CA9
        DB $07,$08,$01,$01,$02,$03,$04,$05,$06,$07,$01,$01,$02,$02,$03,$03 ; $2CB9
        DB $04,$04,$01,$01,$01,$01,$01,$02,$02,$02,$20,$2E,$07,$D8,$2C,$01 ; $2CC9
        DB $06,$3F,$3F,$FF,$FF,$3F,$3F,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E ; $2CD9
        DB $03,$18,$02,$1E,$04,$3A,$26,$4F,$BB,$C0,$CB,$60,$C8,$3A,$12,$4F ; $2CE9
        DB $CB,$67,$C0,$FD,$21,$60,$4E,$FD,$CB,$00,$66,$C0,$DD,$21,$77,$4E ; $2CF9
        DB $06,$08,$11,$0A,$00,$DD,$CB,$00,$7E,$28,$05,$DD,$19,$10,$F6,$C9 ; $2D09
        DB $FD,$CB,$00,$6E,$C0,$21,$42,$4F,$CB,$CE,$FD,$7E,$0A,$F6,$80,$DD ; $2D19
        DB $77,$00,$E6,$07,$FF,$5B,$40,$2D,$7B,$FD,$86,$05,$DD,$77,$01,$7A ; $2D29
        DB $FD,$86,$09,$DD,$77,$02,$C9,$03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03 ; $2D39
        DB $0A,$FD,$0A,$FC,$03,$FC,$FC,$21,$77,$4E,$06,$08,$CD,$6E,$2D,$11 ; $2D49
        DB $0A,$00,$19,$10,$F7,$C9,$21,$7A,$4E,$06,$08,$CD,$C2,$2D,$11,$0A ; $2D59
        DB $00,$19,$10,$F7,$C9,$7E,$E6,$E0,$FE,$80,$C0,$E5,$7E,$E6,$07,$5F ; $2D69
        DB $16,$00,$E5,$21,$B2,$2D,$19,$19,$5E,$23,$56,$E1,$23,$7E,$83,$FE ; $2D79
        DB $A0,$30,$22,$77,$5F,$23,$7E,$82,$FE,$08,$38,$19,$FE,$5B,$30,$15 ; $2D89
        DB $77,$57,$23,$E5,$CB,$66,$20,$03,$23,$23,$23,$CD,$F8,$24,$E1,$CB ; $2D99
        DB $EE,$CB,$FE,$E1,$C9,$E1,$CB,$F6,$C9,$00,$FE,$02,$FE,$02,$00,$02 ; $2DA9
        DB $02,$00,$02,$FE,$02,$FE,$00,$FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5,$CB ; $2DB9
        DB $76,$CB,$B6,$C4,$EA,$2D,$E1,$CB,$6E,$C8,$7E,$EE,$70,$77,$E5,$DB ; $2DC9
        DB $08,$CD,$EA,$2D,$E1,$DB,$08,$A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD,$EE ; $2DD9
        DB $C9,$CB,$66,$11,$03,$00,$28,$01,$19,$23,$7E,$D3,$0C,$23,$5E,$23 ; $2DE9
        DB $56,$EB,$36,$80,$C9,$FD,$21,$77,$4E,$06,$08,$C5,$CD,$11,$2E,$C1 ; $2DF9
        DB $11,$0A,$00,$FD,$19,$10,$F4,$C9,$FD,$46,$00,$CB,$78,$C8,$FD,$CB ; $2E09
        DB $03,$7E,$C0,$CB,$70,$20,$28,$CB,$68,$C8,$FD,$7E,$01,$FE,$98,$38 ; $2E19
        DB $27,$21,$12,$4F,$CB,$6E,$20,$17,$FD,$7E,$02,$D6,$2F,$FE,$02,$30 ; $2E29
        DB $0E,$CB,$EE,$21,$41,$4F,$CB,$DE,$21,$D3,$2C,$F3,$CD,$D9,$2E,$FD ; $2E39
        DB $36,$00,$00,$FD,$CB,$03,$FE,$C9,$CD,$FD,$21,$CD,$6E,$2E,$CD,$C5 ; $2E49
        DB $23,$CD,$6E,$2E,$CD,$80,$26,$CD,$6E,$2E,$CD,$24,$29,$CD,$6E,$2E ; $2E59
        DB $FD,$CB,$00,$AE,$C9,$DD,$CB,$00,$7E,$C8,$18,$19,$FD,$21,$77,$4E ; $2E69
        DB $D9,$06,$08,$11,$0A,$00,$D9,$CD,$89,$2E,$D9,$FD,$19,$10,$F7,$C9 ; $2E79
        DB $FD,$CB,$00,$7E,$C8,$79,$FD,$96,$01,$84,$BD,$D0,$78,$FD,$96,$02 ; $2E89
        DB $82,$BB,$D0,$FD,$CB,$00,$F6,$DD,$CB,$00,$EE,$C9,$7E,$A7,$CA,$AC ; $2E99
        DB $2E,$35,$C9,$23,$CB,$7E,$C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$D0 ; $2EA9
        DB $2E,$E1,$CB,$6E,$C8,$7E,$EE,$70,$77,$E5,$DB,$08,$CD,$D0,$2E,$E1 ; $2EB9
        DB $DB,$08,$A7,$C8,$CB,$DE,$C9,$CB,$66,$11,$05,$00,$28,$01,$19,$23 ; $2EC9
        DB $7E,$D3,$0C,$23,$5E,$23,$56,$D5,$23,$5E,$23,$56,$E1,$1A,$08,$1A ; $2ED9
        DB $13,$D6,$28,$ED,$44,$4F,$1A,$13,$D9,$47,$D9,$08,$47,$08,$1A,$13 ; $2EE9
        DB $77,$23,$10,$FA,$70,$09,$D9,$10,$F1,$C9,$3E,$01,$32,$D8,$4F,$DD ; $2EF9
        DB $21,$FC,$4E,$DD,$7E,$00,$47,$E6,$C0,$FE,$80,$C0,$78,$1F,$1F,$E6 ; $2F09
        DB $03,$FF,$5D,$A6,$2F,$47,$FD,$21,$60,$4E,$DD,$7E,$03,$FD,$96,$05 ; $2F19
        DB $1E,$00,$30,$07,$80,$38,$04,$CB,$C3,$ED,$44,$57,$FE,$16,$30,$02 ; $2F29
        DB $CB,$D3,$DD,$7E,$04,$FD,$96,$09,$30,$07,$80,$38,$04,$CB,$CB,$ED ; $2F39
        DB $44,$FE,$16,$30,$02,$CB,$DB,$08,$0E,$80,$7B,$E6,$0C,$FE,$0C,$20 ; $2F49
        DB $02,$CB,$E9,$08,$CB,$38,$BA,$38,$1F,$CB,$E1,$DD,$7E,$04,$CB,$4B ; $2F59
        DB $28,$06,$80,$80,$C6,$02,$18,$08,$D6,$0A,$CB,$69,$28,$02,$D6,$08 ; $2F69
        DB $57,$DD,$7E,$03,$80,$5F,$18,$1B,$DD,$7E,$03,$CB,$43,$28,$06,$80 ; $2F79
        DB $80,$C6,$06,$18,$08,$D6,$0E,$CB,$69,$28,$02,$D6,$08,$5F,$DD,$7E ; $2F89
        DB $04,$80,$57,$21,$0D,$4F,$E5,$CD,$F8,$24,$E1,$71,$C9,$02,$04,$06 ; $2F99
        DB $08,$7E,$E6,$07,$CA,$B1,$2F,$34,$CB,$5E,$CB,$9E,$20,$15,$CB,$7E ; $2FA9
        DB $C8,$7E,$EE,$81,$77,$DB,$08,$E5,$CD,$CC,$2F,$E1,$DB,$08,$A7,$C8 ; $2FB9
        DB $CB,$F6,$C9,$CB,$66,$28,$15,$11,$0E,$30,$CB,$6E,$3E,$08,$28,$02 ; $2FC9
        DB $3E,$10,$D9,$47,$D9,$0E,$27,$3E,$01,$C3,$F8,$2F,$11,$06,$30,$CB ; $2FD9
        DB $6E,$0E,$26,$3E,$02,$28,$04,$0E,$24,$3E,$04,$D9,$06,$02,$D9,$08 ; $2FE9
        DB $23,$7E,$D3,$0C,$23,$7E,$23,$66,$6F,$D9,$C3,$F3,$2E,$A0,$A2,$0A ; $2FF9
        DB $08,$0A,$08,$A0,$A2,$20,$20,$80,$80,$20,$20,$80,$20,$20,$20,$80 ; $3009
        DB $80,$20,$20,$80,$20,$D1,$19,$EB,$E1,$C9,$08,$2B,$A9,$FF,$37,$00 ; $3019
        DB $55,$08,$84,$2B,$4F,$08,$2B,$B1,$3A,$F3,$4F,$3D,$C8,$FF,$37,$28 ; $3029
        DB $08,$2B,$B9,$55,$04,$84,$2D,$4F,$3D,$C8,$FF,$08,$2B,$C1,$37,$50 ; $3039
        DB $55,$0C,$84,$2F,$4F,$3D,$08,$2B,$C9,$C8,$FF,$37,$78,$55,$04,$84 ; $3049
        DB $31,$08,$2B,$D1,$4F,$C9,$CD,$F8,$2B,$19,$79,$86,$08,$2B,$D9,$27 ; $3059
        DB $77,$23,$78,$8E,$27,$77,$21,$08,$2B,$E1,$DE,$4F,$CB,$FE,$C9,$CD ; $3069
        DB $F8,$2B,$08,$2B,$E9,$19,$01,$08,$C4,$11,$48,$01,$DD,$08,$2B,$F1 ; $3079
        DB $21,$0D,$02,$F3,$FF,$36,$C9,$21,$08,$2B,$F9,$29,$4F,$3A,$26,$4F ; $3089
        DB $5F,$16,$00,$02,$2C,$01,$19,$C9,$08,$2C,$03,$3E,$5F,$D3,$01,$CD ; $3099
        DB $82,$2C,$FE,$08,$2C,$0B,$F0,$3E,$04,$30,$2A,$FF,$77,$00,$08,$2C ; $30A9
        DB $13,$47,$0F,$0F,$0F,$E6,$1F,$D6,$0A,$08,$2C,$1B,$FE,$0D,$38,$E4 ; $30B9
        DB $78,$F6,$07,$D3,$08,$2C,$23,$01,$FF,$77,$00,$E6,$03,$4F,$47,$08 ; $30C9
        DB $2C,$2B,$04,$3E,$08,$17,$10,$FD,$57,$A6,$08,$2C,$33,$20,$EF,$7A ; $30D9
        DB $B6,$E6,$F0,$B1,$77,$08,$2C,$3B,$E6,$0F,$FF,$5B,$97,$2C,$D9,$FF ; $30E9
        DB $08,$2C,$43,$5B,$A1,$2C,$EB,$01,$55,$54,$00,$01,$AA,$A4,$00,$05 ; $30F9
        DB $AA,$A5,$00,$16,$AA,$A9,$40,$5A,$BF,$EA,$50,$6A,$BF,$EA,$90,$6A ; $3109
        DB $FA,$FA,$90,$6B,$FA,$FE,$90,$6B,$EA,$BE,$90,$6B,$EA,$BE,$90,$6B ; $3119
        DB $EA,$BE,$90,$6B,$FA,$FE,$90,$6A,$FA,$FA,$90,$6A,$BF,$EA,$90,$5A ; $3129
        DB $BF,$EA,$50,$16,$AA,$A9,$40,$05,$AA,$A5,$00,$01,$AA,$A4,$00,$01 ; $3139
        DB $55,$54,$00 ; $3149
; Bank 1
SOUND_EVENT_00:
        DB $02
        DW SOUND_STREAM_31E1
SOUND_EVENT_01:
        DB $01
        DW SOUND_STREAM_31F6
SOUND_EVENT_02:
        DB $03
        DW SOUND_STREAM_320B
SOUND_EVENT_03:
        DB $02
        DW SOUND_STREAM_3235
SOUND_EVENT_04:
        DB $02
        DW SOUND_STREAM_32AF
SOUND_EVENT_05:
        DB $02
        DW SOUND_STREAM_3298
SOUND_EVENT_06:
        DB $02
        DW SOUND_STREAM_3194
SOUND_EVENT_07:
        DB $02
        DW SOUND_STREAM_3194
; Bank 2
SOUND_EVENT_08:
        DB $02
        DW SOUND_STREAM_31A5
SOUND_EVENT_09:
        DB $02
        DW SOUND_STREAM_3220
SOUND_EVENT_10:
        DB $02
        DW SOUND_STREAM_32AF
SOUND_EVENT_11:
        DB $02
        DW SOUND_STREAM_32C9
SOUND_EVENT_12:
        DB $02
        DW SOUND_STREAM_32AF
SOUND_EVENT_13:
        DB $02
        DW SOUND_STREAM_3194
SOUND_EVENT_14:
        DB $02
        DW SOUND_STREAM_3194
SOUND_EVENT_15:
        DB $02
        DW SOUND_STREAM_3194
; Bank 3
SOUND_EVENT_16:
        DB $02
        DW SOUND_STREAM_31B7
SOUND_EVENT_17:
        DB $03
        DW SOUND_STREAM_327E
SOUND_EVENT_18:
        DB $02
        DW SOUND_STREAM_326B
SOUND_EVENT_19:
        DB $02
        DW SOUND_STREAM_32AF
SOUND_EVENT_20:
        DB $02
        DW SOUND_STREAM_324E
SOUND_EVENT_21:
        DB $02
        DW SOUND_STREAM_3194
SOUND_EVENT_22:
        DB $02
        DW SOUND_STREAM_3194
SOUND_EVENT_23:
        DB $02
        DW SOUND_STREAM_3194

SOUND_STREAM_3194:
        DB SND_PORT_10,$20
        DB SND_PORT_11,$37
        DB SND_PORT_12,$4F
        DB SND_PORT_13,$2C
        DB SND_PORT_14,$00
        DB SND_PORT_15,$0F
        DB SND_PORT_16,$FF
        DB SND_YIELD,$1E
        DB SND_END

SOUND_STREAM_31A5:
        DB $0C,$00,$30,$01,$37,$02,$4F,$03,$2C,$04,$81,$05,$0E,$06,$FC,$0B ; $31A5
        DB $68,$0C ; $31B5

SOUND_STREAM_31B7:
        DB $0C,$00,$30,$06,$FE,$05,$0F,$04,$81,$03,$3E,$02,$A8,$01,$6A,$0B ; $31B7
        DB $42,$03,$37,$02,$85,$01,$5E,$0B,$16,$03,$34,$02,$7E,$01,$54,$0B ; $31C7
        DB $34,$03,$3E,$02,$A8,$01,$6A,$0B,$34,$0C ; $31D7

SOUND_STREAM_31E1:
        DB SND_PORT_10,$80
        DB SND_PORT_11,$20
        DB SND_PORT_12,$40
        DB SND_PORT_13,$30
        DB SND_PORT_15,$07
        DB SND_PORT_16,$77
        DB SND_MODULATOR_1,$90,$02,$40,$C0,$00,$10
        DB SND_YIELD,$01

SOUND_STREAM_31F6:
        DB SND_PORT_10,$40
        DB SND_PORT_11,$40
        DB SND_PORT_12,$50
        DB SND_PORT_13,$60
        DB SND_PORT_15,$04
        DB SND_PORT_16,$44
        DB SND_YIELD,$10
        DB SND_PORT_10,$60
        DB SND_YIELD,$10
        DB SND_JUMP
        DW SOUND_STREAM_31F6

SOUND_STREAM_320B:
        DB SND_PORT_10,$14
        DB SND_PORT_11,$14
        DB SND_PORT_12,$1E
        DB SND_PORT_13,$28
        DB SND_PORT_15,$0A
        DB SND_PORT_16,$AA
        DB SND_MODULATOR_1,$9C,$01,$20,$60,$01,$10
        DB SND_YIELD,$01

SOUND_STREAM_3220:
        DB SND_PORT_10,$1E
        DB SND_PORT_11,$20
        DB SND_PORT_12,$28
        DB SND_PORT_13,$30
        DB SND_PORT_15,$07
        DB SND_PORT_16,$77
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$10
        DB SND_PORT_10,$20
        DB SND_YIELD,$10
        DB SND_END

SOUND_STREAM_3235:
        DB SND_PORT_10,$50
        DB SND_PORT_11,$30
        DB SND_PORT_12,$38
        DB SND_PORT_13,$40
        DB SND_PORT_15,$07
        DB SND_PORT_16,$77
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$10
        DB SND_PORT_10,$54
        DB SND_YIELD,$10
        DB SND_PORT_10,$50
        DB SND_YIELD,$10
        DB SND_END

SOUND_STREAM_324E:
        DB SND_PORT_10,$20
        DB SND_PORT_11,$20
        DB SND_PORT_12,$28
        DB SND_PORT_13,$30
        DB SND_PORT_15,$07
        DB SND_PORT_16,$77
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$10
        DB SND_PORT_15,$00
        DB SND_PORT_16,$00
        DB SND_YIELD,$04
        DB SND_PORT_15,$07
        DB SND_PORT_16,$77
        DB SND_YIELD,$10
        DB SND_END

SOUND_STREAM_326B:
        DB SND_PORT_10,$50
        DB SND_PORT_11,$20
        DB SND_PORT_12,$30
        DB SND_PORT_13,$40
        DB SND_PORT_15,$37
        DB SND_PORT_16,$77
        DB SND_PORT_17,$07
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$20
        DB SND_END

SOUND_STREAM_327E:
        DB SND_PORT_10,$40
        DB SND_PORT_11,$20
        DB SND_PORT_12,$25
        DB SND_PORT_13,$2A
        DB SND_PORT_15,$18
        DB SND_PORT_16,$88
        DB SND_PORT_17,$44
        DB SND_MODULATOR_1,$81,$01,$04,$44,$01,$17
        DB SND_AUX_COUNTDOWN,$08
        DB SND_YIELD,$1E
        DB SND_END

SOUND_STREAM_3298:
        DB SND_PORT_10,$20
        DB SND_PORT_11,$5E
        DB SND_PORT_12,$4A
        DB SND_PORT_13,$3E
        DB SND_PORT_14,$81
        DB SND_PORT_15,$06
        DB SND_PORT_16,$66
        DB SND_MODULATOR_1,$84,$0F,$81,$8D,$01,$14
        DB SND_YIELD,$02

SOUND_STREAM_32AF:
        DB SND_PORT_10,$40
        DB SND_PORT_11,$20
        DB SND_PORT_12,$27
        DB SND_PORT_13,$35
        DB SND_PORT_15,$18
        DB SND_PORT_16,$88
        DB SND_PORT_17,$20
        DB SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$1E
        DB SND_END

SOUND_STREAM_32C9:
        DB SND_PORT_10,$03
        DB SND_PORT_11,$70
        DB SND_PORT_12,$40
        DB SND_PORT_13,$90
        DB SND_PORT_15,$3E
        DB SND_PORT_16,$EE
        DB SND_PORT_17,$08
        DB SND_MODULATOR_1,$83,$14,$08,$48,$10,$17
        DB SND_AUX_COUNTDOWN,$10
        DB SND_YIELD,$40
        DB SND_END
        DB $24,$E1,$08,$2D,$A8,$CB,$EE,$CB,$FE,$E1,$C9,$E1,$CB,$08,$2D,$B0 ; $32E3
        DB $F6,$C9,$00,$FE,$02,$FE,$02,$00,$08,$2D,$B8,$02,$02,$00,$02,$FE ; $32F3
        DB $02,$FE,$00,$08,$2D,$C0,$FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5,$08,$2D ; $3303
        DB $C8,$CB,$76,$CB,$B6,$C4,$EA,$2D,$E1,$08,$2D,$D0,$CB,$6E,$C8,$7E ; $3313
        DB $EE,$70,$77,$E5,$08,$2D,$D8,$DB,$08,$CD,$EA,$2D,$E1,$DB,$08,$08 ; $3323
        DB $2D,$E0,$A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD,$08,$2D,$E8,$EE,$C9,$CB ; $3333
        DB $66,$11,$03,$00,$28,$08,$2D,$F0,$01,$19,$23,$7E,$D3,$0C,$23,$5E ; $3343
        DB $06,$2D,$F8,$23,$56,$EB,$36,$80,$C9,$08,$2D,$FE,$FD,$21,$77,$4E ; $3353
        DB $06,$08,$C5,$CD,$08,$2E,$06,$11,$2E,$C1,$11,$0A,$00,$FD,$19,$08 ; $3363
        DB $2E,$0E,$10,$F4,$C9,$FD,$46,$00,$CB,$78,$08,$2E,$16,$C8,$FD,$CB ; $3373
        DB $03,$7E,$C0,$CB,$70,$08,$2E,$1E,$20,$28,$CB,$68,$C8,$FD,$7E,$01 ; $3383
        DB $08,$2E,$26,$FE,$98,$38,$27,$21,$12,$4F,$CB,$08,$2E,$2E,$6E,$20 ; $3393
        DB $17,$FD,$7E,$02,$D6,$2F,$08,$2E,$36,$FE,$02,$30,$0E,$CB,$EE,$21 ; $33A3
        DB $41,$08,$2E,$3E,$4F,$CB,$DE,$21,$D3,$2C,$F3,$CD,$08,$2E,$46,$D9 ; $33B3
        DB $2E,$FD,$36,$00,$00,$FD,$CB,$08,$2E,$4E,$03,$FE,$C9,$CD,$FD,$21 ; $33C3
        DB $CD,$6E,$08,$2E,$56,$2E,$CD,$C5,$23,$CD,$6E,$2E,$CD,$08,$2E,$5E ; $33D3
        DB $80,$26,$CD,$6E,$2E,$CD,$24,$29,$08,$2E,$66,$CD,$6E,$2E,$FD,$CB ; $33E3
        DB $00,$AE,$C9,$08,$2E,$6E,$DD,$CB,$00,$7E,$C8,$18,$19,$C3,$DA,$34 ; $33F3
        DB $C3,$09,$34,$C3,$37,$35 ; $3403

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

SOUND_SELECT_342F:
        SRL A
        JR C,SOUND_SELECT_3439
        INC DE
        INC DE
        INC DE
        JR NZ,SOUND_SELECT_342F
        RET

SOUND_SELECT_3439:
        LD HL,RAM_SOUND_PRIORITY
        PUSH HL
        LD A,(HL)
        DEC A
        JR NZ,SOUND_SELECT_3447
        LD HL,(RAM_SOUND_STREAM)
        LD (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_3447:
        LD A,(DE)
        INC HL
        POP HL
        CP (HL)
        RET C
        JR NZ,SOUND_SELECT_3454
        LD A,(RAM_SOUND_AUX_COUNTDOWN)
        AND A
        RET NZ
        LD A,(HL)

SOUND_SELECT_3454:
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
        CALL SOUND_DISABLE_MODULATORS
        LD HL,(RAM_SOUND_STREAM)
        EX DE,HL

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

SOUND_DISABLE_MODULATORS:
        XOR A
        LD (RAM_SOUND_MODULATOR_1),A
        LD (RAM_SOUND_MODULATOR_2),A
        RET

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


SOUND_JUMP_STREAM:
        EX DE,HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        RET

SOUND_SET_AUX_COUNTDOWN:
        LD A,(DE)
        LD (RAM_SOUND_AUX_COUNTDOWN),A
        INC DE
        RET

SOUND_YIELD:
        POP HL
        LD A,(DE)
        LD (RAM_SOUND_COUNTDOWN),A
        INC DE
        EX DE,HL
        LD (RAM_SOUND_STREAM),HL
        RET

SOUND_END_STREAM:
        POP HL
        LD HL,(RAM_SOUND_SAVED_STREAM)
        LD A,H
        OR L
        JR Z,SOUND_RESET
        CALL SOUND_DISABLE_MODULATORS
        LD (RAM_SOUND_STREAM),HL
        LD A,$01
        LD (RAM_SOUND_PRIORITY),A
        RET

SOUND_RESET:
        CALL SOUND_DISABLE_MODULATORS
        LD (RAM_SOUND_COUNTDOWN),A
        LD (RAM_SOUND_PRIORITY),A
        LD H,A
        LD L,A
        LD (RAM_SOUND_SAVED_STREAM),HL
        LD BC,$0818

SOUND_34EB:
        OUT (C),A
        DJNZ SOUND_34EB
        RET

SOUND_SETUP_MODULATOR_1:
        LD HL,RAM_SOUND_MODULATOR_1
        JR SOUND_34F8

SOUND_SETUP_MODULATOR_2:
        LD HL,RAM_SOUND_MODULATOR_2

SOUND_34F8:
        CALL SOUND_COPY_BYTE
        BIT 2,A
        JR Z,SOUND_3504
        LD A,$FF
        LD (RAM_SOUND_COUNTDOWN),A

SOUND_3504:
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
        DW SOUND_SETUP_MODULATOR_1 ; command $08
        DW SOUND_SETUP_MODULATOR_2 ; command $09
        DW SOUND_SET_AUX_COUNTDOWN ; command $0A
        DW SOUND_YIELD ; command $0B
        DW SOUND_END_STREAM ; command $0C
        DW SOUND_JUMP_STREAM ; command $0D

; Remaining original bytes.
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
        JR NC,SOUND_3572
        LD (HL),$01

SOUND_3572:
        LD A,(HL)
        BIT 0,C
        JR Z,SOUND_3579
        NEG

SOUND_3579:
        INC HL
        BIT 4,C
        JR NZ,SOUND_35A9
        ADD A,(HL)
        LD (HL),A
        LD B,E
        CP E
        JR C,SOUND_358E
        LD B,D
        CP D
        JR NC,SOUND_358E

SOUND_3588:
        INC HL
        LD C,(HL)
        OUT (C),A
        POP DE
        RET

SOUND_358E:
        BIT 1,C
        JR Z,SOUND_3599
        LD A,C
        XOR $01
        EX (SP),HL
        LD (HL),A
        EX (SP),HL
        LD C,A

SOUND_3599:
        BIT 0,C
        LD (HL),D
        JR NZ,SOUND_359F
        LD (HL),E

SOUND_359F:
        LD A,B
        BIT 3,C
        JR Z,SOUND_35A7
        DEC HL
        INC (HL)
        INC HL

SOUND_35A7:
        JR SOUND_3588

SOUND_35A9:
        LD A,D
        SUB E
        LD B,A
        LD A,R

SOUND_35AE:
        SUB B
        JP NC,SOUND_35AE
        ADD A,B
        ADD A,E
        JR SOUND_3588

SOUND_HOLD_COUNTDOWN:
        LD A,$02
        LD (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC (HL)
        RET
        DB $7E,$C8,$08,$2F,$BA,$7E,$EE,$81,$77,$DB,$08,$E5,$CD,$08,$2F,$C2 ; $35BE
        DB $CC,$2F,$E1,$DB,$08,$A7,$C8,$CB,$08,$2F,$CA,$F6,$C9,$CB,$66,$28 ; $35CE
        DB $15,$11,$0E,$08,$2F,$D2,$30,$CB,$6E,$3E,$08,$28,$02,$3E,$08,$2F ; $35DE
        DB $DA,$10,$D9,$47,$D9,$0E,$27,$3E,$01,$08,$2F,$E2,$C3,$F8,$2F,$11 ; $35EE
        DB $06,$30,$CB,$6E,$08,$2F,$EA,$0E,$26,$3E,$02,$28,$04,$0E,$24,$08 ; $35FE
        DB $2F,$F2,$3E,$04,$D9,$06,$02,$D9,$08,$23,$08,$2F,$FA,$7E,$D3,$0C ; $360E
        DB $23,$7E,$23,$66,$6F,$08,$30,$02,$D9,$C3,$F3,$2E,$A0,$A2,$0A,$08 ; $361E
        DB $08,$30,$0A,$0A,$08,$A0,$A2,$20,$20,$80,$80,$08,$30,$12,$20,$20 ; $362E
        DB $80,$20,$20,$20,$80,$80,$04,$30,$1A,$20,$20,$80,$20,$00,$45,$4E ; $363E
        DB $20,$45,$52,$52,$4F,$52,$20,$2D,$20,$45,$4E,$44,$20,$4F,$46,$20 ; $364E
        DB $44,$49,$52,$45,$43,$54,$4F,$52,$59,$00,$FF,$FF,$FF,$FF,$FF,$FF ; $365E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $366E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $367E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $368E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $369E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $36AE
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $36BE
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $36CE
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $36DE
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $36EE
        DB $FF,$FF,$78,$37,$88,$37,$98,$37,$A6,$37,$B6,$37,$C6,$37,$D6,$37 ; $36FE
        DB $E4,$37,$F4,$37,$14,$38,$34,$38,$54,$38,$74,$38,$86,$38,$94,$38 ; $370E
        DB $9A,$38,$9E,$38,$A4,$38,$B6,$38,$DC,$38,$1E,$39,$30,$39,$40,$39 ; $371E
        DB $52,$39,$64,$39,$64,$39,$72,$39,$72,$39,$80,$39,$86,$39,$8C,$39 ; $372E
        DB $80,$39,$96,$39,$96,$39,$A2,$39,$A2,$39,$AE,$39,$BA,$39,$AE,$39 ; $373E
        DB $BA,$39,$C6,$39,$C6,$39,$CA,$39,$CA,$39,$CE,$39,$CE,$39,$D4,$39 ; $374E
        DB $D4,$39,$DA,$39,$DA,$39,$E8,$39,$E8,$39,$F6,$39,$F6,$39,$08,$3A ; $375E
        DB $08,$3A,$1A,$3A,$20,$3A,$2E,$3A,$1A,$3A,$02,$07,$03,$00,$03,$00 ; $376E
        DB $0F,$C0,$0E,$C0,$3E,$F0,$38,$B0,$30,$30,$02,$07,$00,$3C,$03,$FC ; $377E
        DB $3F,$B0,$FA,$F0,$EA,$C0,$0B,$C0,$0F,$00,$02,$06,$00,$00,$FC,$00 ; $378E
        DB $2F,$C0,$0A,$FC,$2F,$C0,$FC,$00,$02,$07,$0F,$00,$0B,$C0,$EA,$C0 ; $379E
        DB $FA,$F0,$3F,$B0,$03,$FC,$00,$3C,$02,$07,$30,$30,$38,$B0,$3E,$F0 ; $37AE
        DB $0E,$C0,$0F,$C0,$03,$00,$03,$00,$02,$07,$00,$F0,$03,$E0,$03,$AB ; $37BE
        DB $0F,$AF,$0E,$FC,$3F,$C0,$3C,$00,$02,$06,$00,$00,$00,$FC,$0F,$E0 ; $37CE
        DB $FE,$80,$0F,$E0,$00,$FC,$02,$07,$F0,$00,$FF,$00,$3B,$F0,$3E,$BC ; $37DE
        DB $0E,$AC,$0F,$80,$03,$C0,$03,$0A,$01,$54,$00,$06,$A9,$00,$10,$00 ; $37EE
        DB $40,$60,$00,$90,$60,$00,$90,$60,$00,$90,$60,$00,$90,$10,$00,$40 ; $37FE
        DB $06,$A9,$00,$01,$54,$00,$03,$0A,$02,$A8,$00,$09,$56,$00,$25,$55 ; $380E
        DB $80,$94,$01,$60,$94,$01,$60,$94,$01,$60,$94,$01,$60,$25,$55,$80 ; $381E
        DB $09,$56,$00,$02,$A8,$00,$03,$0A,$01,$54,$00,$06,$A9,$00,$1A,$AA ; $382E
        DB $40,$69,$56,$90,$69,$06,$90,$69,$06,$90,$69,$56,$90,$1A,$AA,$40 ; $383E
        DB $06,$A9,$00,$01,$54,$00,$03,$0A,$02,$A8,$00,$09,$56,$00,$25,$55 ; $384E
        DB $80,$96,$A9,$60,$96,$59,$60,$96,$A9,$60,$96,$A9,$60,$25,$55,$80 ; $385E
        DB $09,$56,$00,$02,$A8,$00,$02,$08,$02,$80,$09,$60,$25,$98,$9A,$56 ; $386E
        DB $95,$A6,$26,$58,$09,$60,$02,$80,$02,$06,$0A,$00,$25,$80,$80,$60 ; $387E
        DB $91,$20,$24,$80,$0A,$00,$01,$04,$28,$92,$86,$28,$01,$02,$90,$60 ; $388E
        DB $01,$04,$14,$5A,$59,$14,$02,$08,$02,$80,$0A,$A0,$29,$A8,$A5,$BA ; $389E
        DB $A6,$BA,$2A,$F8,$0A,$A0,$02,$80,$03,$0C,$00,$14,$00,$00,$55,$00 ; $38AE
        DB $01,$59,$40,$05,$56,$50,$15,$55,$94,$5F,$F5,$95,$57,$FD,$55,$15 ; $38BE
        DB $FD,$54,$05,$5D,$50,$01,$0D,$40,$00,$55,$00,$00,$14,$00,$04,$10 ; $38CE
        DB $00,$0F,$F0,$00,$00,$3F,$FC,$00,$00,$FF,$EF,$00,$03,$F7,$FB,$C0 ; $38DE
        DB $0F,$F5,$FA,$F0,$3F,$57,$FB,$FC,$FF,$F7,$EA,$FF,$EF,$FF,$FF,$FF ; $38EE
        DB $EA,$BF,$FF,$FF,$FE,$AF,$D5,$7F,$3F,$EF,$57,$FC,$0F,$AD,$57,$F0 ; $38FE
        DB $03,$EF,$5F,$C0,$00,$FF,$FF,$00,$00,$3F,$FC,$00,$00,$0F,$F0,$00 ; $390E
        DB $02,$08,$00,$00,$00,$00,$01,$40,$06,$90,$06,$90,$01,$40,$00,$00 ; $391E
        DB $00,$00,$02,$07,$00,$00,$02,$80,$2F,$F8,$2F,$F8,$2A,$A8,$02,$80 ; $392E
        DB $00,$00,$02,$08,$0F,$F0,$3F,$FC,$F5,$5F,$F6,$9F,$F6,$9F,$F5,$5F ; $393E
        DB $3F,$FC,$0F,$F0,$02,$08,$00,$00,$05,$50,$15,$54,$14,$14,$14,$14 ; $394E
        DB $15,$54,$05,$50,$00,$00,$03,$04,$00,$15,$03,$D7,$D7,$20,$D7,$D7 ; $395E
        DB $0C,$00,$15,$01,$03,$04,$00,$15,$02,$D7,$D7,$30,$D7,$D7,$08,$00 ; $396E
        DB $15,$03,$02,$02,$00,$00,$66,$66,$02,$02,$BB,$BA,$BB,$BA,$02,$04 ; $397E
        DB $77,$77,$40,$01,$40,$01,$77,$77,$02,$05,$1D,$00,$66,$40,$DD,$C0 ; $398E
        DB $66,$40,$1D,$00,$02,$05,$2E,$00,$99,$80,$EE,$C0,$99,$80,$2E,$00 ; $399E
        DB $02,$05,$04,$00,$1D,$00,$7D,$00,$1D,$00,$04,$00,$02,$05,$80,$80 ; $39AE
        DB $22,$00,$08,$00,$22,$00,$80,$80,$01,$02,$D0,$70,$01,$02,$70,$D0 ; $39BE
        DB $01,$04,$14,$BE,$BE,$14,$01,$04,$28,$7D,$7D,$28,$02,$06,$0F,$00 ; $39CE
        DB $35,$C0,$EF,$B0,$EF,$B0,$35,$C0,$0F,$00,$02,$06,$0F,$00,$3A,$C0 ; $39DE
        DB $DF,$70,$DF,$70,$3A,$C0,$0F,$00,$02,$08,$03,$C0,$0D,$70,$3F,$FC ; $39EE
        DB $EE,$7B,$ED,$BB,$3F,$FC,$0D,$70,$03,$C0,$02,$08,$03,$C0,$0E,$B0 ; $39FE
        DB $3F,$FC,$DD,$B7,$DE,$77,$3F,$FC,$0E,$B0,$03,$C0,$01,$04,$3C,$EB ; $3A0E
        DB $EB,$3C,$02,$06,$2A,$80,$4F,$10,$70,$D0,$70,$D0,$4F,$10,$2A,$80 ; $3A1E
        DB $02,$08,$15,$54,$8F,$F2,$B2,$8E,$B4,$1E,$B4,$1E,$B2,$8E,$8F,$F2 ; $3A2E
        DB $15,$54,$20,$2D,$20,$54,$52,$41,$43,$4B,$3D,$FF,$FF,$20,$53,$45 ; $3A3E
        DB $43,$54,$4F,$52,$3D,$FF,$FF,$0D,$0A,$07,$00,$FF,$FF,$FF,$FF,$FF ; $3A4E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $3A5E
        DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; $3A6E
        DB $FF,$7C,$FE,$55,$38,$04,$CB,$88,$18,$0A,$7C,$DD,$BE,$09,$28,$01 ; $3A7E
        DB $0C,$22,$68,$4E,$DD,$CB,$00,$76,$DD,$CB,$00,$B6,$20,$02,$0D,$F8 ; $3A8E
        DB $78,$A7,$28,$07,$FF,$5D,$0E,$2B,$DD,$77,$0A,$DD,$5E,$05,$DD,$56 ; $3A9E
        DB $09,$DD,$7E,$0A,$01,$0C,$00,$21,$00,$37,$DD,$CB,$00,$66,$CA,$CF ; $3AAE
        DB $24,$D5,$FF,$5B,$FF,$2A,$E1,$19,$EB,$21,$10,$37,$C3,$CF,$24,$DD ; $3ABE
        DB $7E,$05,$FE,$10,$30,$09,$DD,$7E,$01,$E6,$F8,$DD,$77,$01,$C9,$DD ; $3ACE
        DB $CB,$00,$AE,$21,$13,$4F,$CB,$CE,$C9,$DD,$CB,$0C,$9E,$DD,$CB,$00 ; $3ADE
        DB $6E,$C0,$DD,$CB,$00,$E6,$DD,$36,$0A,$08,$21,$40,$4F,$CB,$D6,$E1 ; $3AEE
        DB $C9,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FF,$FF,$01,$01,$03 ; $3AFE
        DB $03,$00,$04,$00,$06,$07,$05,$00,$02,$01,$03,$FD,$21,$60,$4E,$79 ; $3B0E
        DB $FD,$96,$05,$84,$BD,$D0,$78,$FD,$96,$09,$82,$BB,$D0,$FD,$CB,$0C ; $3B1E
        DB $DE,$C9,$21,$13,$4F,$7E,$A7,$C8,$1F,$38,$3F,$1F,$11,$40,$4F,$38 ; $3B2E
        DB $2B,$1F,$38,$3F,$CB,$D6,$EB,$CB,$C6,$3E,$04,$32,$FF,$4F,$3E,$20 ; $3B3E
        DB $D3,$0C,$21,$68,$01,$11,$00,$31,$0E,$13,$06,$04,$1A,$13,$77,$23 ; $3B4E
        DB $10,$FA,$D5,$11,$24,$00,$19,$D1,$0D,$20,$EF,$C9,$36,$00,$EB,$CB ; $3B5E
        DB $CE,$21,$DE,$4F,$CB,$F6,$3E,$26,$18,$D1,$CB,$86,$CB,$D6,$11,$63 ; $3B6E
        DB $7D,$18,$07,$CB,$96,$CB,$C6,$11,$7D,$63,$0E,$02,$28,$02,$0E,$06 ; $3B7E
        DB $ED,$51,$0C,$ED,$59,$C9,$E5,$CB,$3B,$CB,$3B,$26,$00,$6A,$54,$29 ; $3B8E
        DB $29,$29,$E5,$29,$29,$19,$D1,$19,$EB,$E1,$C9,$FF,$37,$00,$55,$08 ; $3B9E
        DB $84,$2B,$4F,$3A,$F3,$4F,$3D,$C8,$FF,$37,$28,$55,$04,$84,$2D,$4F ; $3BAE
        DB $3D,$C8,$FF,$37,$50,$55,$0C,$84,$2F,$4F,$3D,$C8,$FF,$37,$78,$55 ; $3BBE
        DB $04,$84,$31,$4F,$C9,$CD,$F8,$2B,$19,$79,$86,$27,$77,$23,$78,$8E ; $3BCE
        DB $27,$77,$21,$DE,$4F,$CB,$FE,$C9,$CD,$F8,$2B,$19,$01,$08,$C4,$11 ; $3BDE
        DB $48,$01,$DD,$21,$0D,$02,$F3,$FF,$36,$C9,$21,$29,$4F,$3A,$26,$4F ; $3BEE
        DB $5F,$16,$00,$19,$C9,$3E,$5F,$D3,$01,$CD,$82,$2C,$FE,$F0,$3E,$04 ; $3BFE
        DB $30,$2A,$FF,$77,$00,$47,$0F,$0F,$0F,$E6,$1F,$D6,$0A,$FE,$0D,$38 ; $3C0E
        DB $E4,$78,$F6,$07,$D3,$01,$FF,$77,$00,$E6,$03,$4F,$47,$04,$3E,$08 ; $3C1E
        DB $17,$10,$FD,$57,$A6,$20,$EF,$7A,$B6,$E6,$F0,$B1,$77,$E6,$0F,$FF ; $3C2E
        DB $5B,$97,$2C,$D9,$FF,$5B,$A1,$2C,$EB,$16,$01,$F3,$3E,$04,$D3,$19 ; $3C3E
        DB $3E,$28,$D3,$0C,$0E,$08,$D9,$1A,$13,$D9,$CD,$8A,$2C,$37,$CB,$12 ; $3C4E
        DB $0D,$20,$F3,$0E,$08,$D9,$1B,$1A,$D9,$CB,$1A,$CD,$8A,$2C,$0D,$20 ; $3C5E
        DB $F4,$CD,$82,$2C,$FE,$04,$28,$06,$21,$D3,$2C,$C3,$D9,$2E,$21,$12 ; $3C6E
        DB $4F,$CB,$EE,$C9,$21,$1F,$4F,$CD,$FB,$2B,$7E,$C9,$47,$72,$23,$72 ; $3C7E
        DB $D5,$11,$27,$00,$19,$D1,$10,$F5,$C9,$CB,$2C,$C3,$2C,$BB,$2C,$B3 ; $3C8E
        DB $2C,$AB,$2C,$EE,$05,$86,$04,$1E,$03,$06,$02,$26,$00,$02,$03,$04 ; $3C9E
        DB $05,$06,$07,$09,$0A,$01,$02,$03,$04,$05,$06,$07,$08,$01,$01,$02 ; $3CAE
        DB $03,$04,$05,$06,$07,$01,$01,$02,$02,$03,$03,$04,$04,$01,$01,$01 ; $3CBE
        DB $01,$01,$02,$02,$02,$20,$2E,$07,$D8,$2C,$01,$06,$3F,$3F,$FF,$FF ; $3CCE
        DB $3F,$3F,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E,$03,$18,$02,$1E,$04 ; $3CDE
        DB $3A,$26,$4F,$BB,$C0,$CB,$60,$C8,$3A,$12,$4F,$CB,$67,$C0,$FD,$21 ; $3CEE
        DB $60,$4E,$FD,$CB,$00,$66,$C0,$DD,$21,$77,$4E,$06,$08,$11,$0A,$00 ; $3CFE
        DB $DD,$CB,$00,$7E,$28,$05,$DD,$19,$10,$F6,$C9,$FD,$CB,$00,$6E,$C0 ; $3D0E
        DB $21,$42,$4F,$CB,$CE,$FD,$7E,$0A,$F6,$80,$DD,$77,$00,$E6,$07,$FF ; $3D1E
        DB $5B,$40,$2D,$7B,$FD,$86,$05,$DD,$77,$01,$7A,$FD,$86,$09,$DD,$77 ; $3D2E
        DB $02,$C9,$03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03,$0A,$FD,$0A,$FC,$03 ; $3D3E
        DB $FC,$FC,$21,$77,$4E,$06,$08,$CD,$6E,$2D,$11,$0A,$00,$19,$10,$F7 ; $3D4E
        DB $C9,$21,$7A,$4E,$06,$08,$CD,$C2,$2D,$11,$0A,$00,$19,$10,$F7,$C9 ; $3D5E
        DB $7E,$E6,$E0,$FE,$80,$C0,$E5,$7E,$E6,$07,$5F,$16,$00,$E5,$21,$B2 ; $3D6E
        DB $2D,$19,$19,$5E,$23,$56,$E1,$23,$7E,$83,$FE,$A0,$30,$22,$77,$5F ; $3D7E
        DB $23,$7E,$82,$FE,$08,$38,$19,$FE,$5B,$30,$15,$77,$57,$23,$E5,$CB ; $3D8E
        DB $66,$20,$03,$23,$23,$23,$CD,$F8,$24,$E1,$CB,$EE,$CB,$FE,$E1,$C9 ; $3D9E
        DB $E1,$CB,$F6,$C9,$00,$FE,$02,$FE,$02,$00,$02,$02,$00,$02,$FE,$02 ; $3DAE
        DB $FE,$00,$FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$EA ; $3DBE
        DB $2D,$E1,$CB,$6E,$C8,$7E,$EE,$70,$77,$E5,$DB,$08,$CD,$EA,$2D,$E1 ; $3DCE
        DB $DB,$08,$A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD,$EE,$C9,$CB,$66,$11,$03 ; $3DDE
        DB $00,$28,$01,$19,$23,$7E,$D3,$0C,$23,$5E,$23,$56,$EB,$36,$80,$C9 ; $3DEE
        DB $FD,$21,$77,$4E,$06,$08,$C5,$CD,$11,$2E,$C1,$11,$0A,$00,$FD,$19 ; $3DFE
        DB $10,$F4,$C9,$FD,$46,$00,$CB,$78,$C8,$FD,$CB,$03,$7E,$C0,$CB,$70 ; $3E0E
        DB $20,$28,$CB,$68,$C8,$FD,$7E,$01,$FE,$98,$38,$27,$21,$12,$4F,$CB ; $3E1E
        DB $6E,$20,$17,$FD,$7E,$02,$D6,$2F,$FE,$02,$30,$0E,$CB,$EE,$21,$41 ; $3E2E
        DB $4F,$CB,$DE,$21,$D3,$2C,$F3,$CD,$D9,$2E,$FD,$36,$00,$00,$FD,$CB ; $3E3E
        DB $03,$FE,$C9,$CD,$FD,$21,$CD,$6E,$2E,$CD,$C5,$23,$CD,$6E,$2E,$CD ; $3E4E
        DB $80,$26,$CD,$6E,$2E,$CD,$24,$29,$CD,$6E,$2E,$FD,$CB,$00,$AE,$C9 ; $3E5E
        DB $DD,$CB,$00,$7E,$C8,$18,$19,$FD,$21,$77,$4E,$D9,$06,$08,$11,$0A ; $3E6E
        DB $00,$D9,$CD,$89,$2E,$D9,$FD,$19,$10,$F7,$C9,$FD,$CB,$00,$7E,$C8 ; $3E7E
        DB $79,$FD,$96,$01,$84,$BD,$D0,$78,$FD,$96,$02,$82,$BB,$D0,$FD,$CB ; $3E8E
        DB $00,$F6,$DD,$CB,$00,$EE,$C9,$7E,$A7,$CA,$AC,$2E,$35,$C9,$23,$CB ; $3E9E
        DB $7E,$C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$D0,$2E,$E1,$CB,$6E,$C8 ; $3EAE
        DB $7E,$EE,$70,$77,$E5,$DB,$08,$CD,$D0,$2E,$E1,$DB,$08,$A7,$C8,$CB ; $3EBE
        DB $DE,$C9,$CB,$66,$11,$05,$00,$28,$01,$19,$23,$7E,$D3,$0C,$23,$5E ; $3ECE
        DB $23,$56,$D5,$23,$5E,$23,$56,$E1,$1A,$08,$1A,$13,$D6,$28,$ED,$44 ; $3EDE
        DB $4F,$1A,$13,$D9,$47,$D9,$08,$47,$08,$1A,$13,$77,$23,$10,$FA,$70 ; $3EEE
        DB $09,$D9,$10,$F1,$C9,$3E,$01,$32,$D8,$4F,$DD,$21,$FC,$4E,$DD,$7E ; $3EFE
        DB $00,$47,$E6,$C0,$FE,$80,$C0,$78,$1F,$1F,$E6,$03,$FF,$5D,$A6,$2F ; $3F0E
        DB $47,$FD,$21,$60,$4E,$DD,$7E,$03,$FD,$96,$05,$1E,$00,$30,$07,$80 ; $3F1E
        DB $38,$04,$CB,$C3,$ED,$44,$57,$FE,$16,$30,$02,$CB,$D3,$DD,$7E,$04 ; $3F2E
        DB $FD,$96,$09,$30,$07,$80,$38,$04,$CB,$CB,$ED,$44,$FE,$16,$30,$02 ; $3F3E
        DB $CB,$DB,$08,$0E,$80,$7B,$E6,$0C,$FE,$0C,$20,$02,$CB,$E9,$08,$CB ; $3F4E
        DB $38,$BA,$38,$1F,$CB,$E1,$DD,$7E,$04,$CB,$4B,$28,$06,$80,$80,$C6 ; $3F5E
        DB $02,$18,$08,$D6,$0A,$CB,$69,$28,$02,$D6,$08,$57,$DD,$7E,$03,$80 ; $3F6E
        DB $5F,$18,$1B,$DD,$7E,$03,$CB,$43,$28,$06,$80,$80,$C6,$06,$18,$08 ; $3F7E
        DB $D6,$0E,$CB,$69,$28,$02,$D6,$08,$5F,$DD,$7E,$04,$80,$57,$21,$0D ; $3F8E
        DB $4F,$E5,$CD,$F8,$24,$E1,$71,$C9,$02,$04,$06,$08,$7E,$E6,$07,$CA ; $3F9E
        DB $B1,$2F,$34,$CB,$5E,$CB,$9E,$20,$15,$CB,$7E,$C8,$7E,$EE,$81,$77 ; $3FAE
        DB $DB,$08,$E5,$CD,$CC,$2F,$E1,$DB,$08,$A7,$C8,$CB,$F6,$C9,$CB,$66 ; $3FBE
        DB $28,$15,$11,$0E,$30,$CB,$6E,$3E,$08,$28,$02,$3E,$10,$D9,$47,$D9 ; $3FCE
        DB $0E,$27,$3E,$01,$C3,$F8,$2F,$11,$06,$30,$CB,$6E,$0E,$26,$3E,$02 ; $3FDE
        DB $28,$04,$0E,$24,$3E,$04,$D9,$06,$02,$D9,$08,$23,$7E,$D3,$0C,$23 ; $3FEE
        DB $7E,$23 ; $3FFE
