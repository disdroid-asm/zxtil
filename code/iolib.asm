; IO routines and arithmetic

CURSORX db 0
CURSORY db 0
CURSORCHR db '>'

; Print the character in a at the cursor position then advance the cursor.
_ECHO:  
        push ix
        push hl
        push de
        push bc
        push af

        push af
        ld a,(CURSORY)
        .3 sla a
        ld h,a
        ld a,(CURSORX)
        .3 sla a
        ld l,a
        pop af
        
        and %01111111
        call PrintChar

        ld a,(CURSORX)
        inc a
        cp 32
        jr z,ECHONL
        ld (CURSORX),a        
ECHODONE:
        pop af
        pop bc
        pop de
        pop hl
        pop ix
        ret
ECHONL: ld a,0
        ld (CURSORX),a
        ld a,(CURSORY)
        inc a
        cp 22
        jr z,ECHOCLR
        ld (CURSORY),a
        jr ECHODONE
ECHOCLR:
        ld a,0
        ld (CURSORY),a
        ld (CURSORX),a
        di
        call _CLEARSCRN
        ei
        jr ECHODONE

; Newline
_CRLF:  ld a,0
        ld (CURSORX),a
        ld a,(CURSORY)
        inc a
        cp 22
        jr z,CRNL
        ld (CURSORY),a
        ret
CRNL:   ld a,0
        ld (CURSORY),a
        di
        call _CLEARSCRN
        ei
        ret

; Move the cursor back one space, stopping at the beginning of the line.
BACKSPACE:
        push af
        call _CURSORBL
        ld a,(CURSORX)
        and a
        jr z,BSWRAP
        dec a
        ld (CURSORX),a
        jr BSDONE
BSWRAP: ld a,31
        ld (CURSORX),a
        ld a,(CURSORY)
        and a
        jr nz,BSUP
        ld a,22
BSUP:   dec a
        ld (CURSORY),a
BSDONE: pop af
        ret

; Display the cursor.
_CURSOR:
        push ix
        push hl
        push de
        push bc
        ld a,(CURSORY)
        .3 sla a
        ld h,a
        ld a,(CURSORX)
        .3 sla a
        ld l,a
        ld a,(CURSORCHR)
        call PrintChar
        pop bc
        pop de
        pop hl
        pop ix
        ret
        ret

; Blank the cursor
_CURSORBL:
        push ix
        push hl
        push de
        push bc
        ld a,(CURSORY)
        .3 sla a
        ld h,a
        ld a,(CURSORX)
        .3 sla a
        ld l,a
        ld a,32
        call PrintChar
        pop bc
        pop de
        pop hl
        pop ix
        ret
        ret

; Read one key, return in a
_KEY:   exx
        call Read_Keyboard_Debounce
        push af
        exx
        pop af
        ret

; Clear the screen
_CLEARSCRN:
        push af
        push bc
        push de
        push hl
        ld hl,0x4000
        call Clear_Screen_Fast
        xor a
        ld (CURSORX),a
        ld (CURSORY),a
        pop hl
        pop de
        pop bc
        pop af
        ret


ISIGN:  ld a,d
        xor b
        ex af,af'
        ld a,d
        and a
        jp p,TST2
        ld hl,0

        sbc hl,de

        ex de,hl
TST2:   ld h,b
        ld l,c
        ld a,b
        and a
        ret p
        ld hl,0
        sbc hl,bc
        ret

OSIGN:  ex af,af'
        ret p
        ex de,hl
        ld hl,0
        and a
        sbc hl,de
        ret

UDSTAR: ld a,l
        ld bc,0x0800
        ld h,c
        ld l,c
DLOOP:  add hl,hl
        adc a
        jr nc,SKADD
        add hl,de
        adc c
SKADD:  djnz DLOOP
        ld c,a
        ret

_US:    ld h,l
        ld l,0
        ld d,l
        ld b,8
SLOOP:  add hl,hl
        jr nc,SKPAD
        add hl,de
SKPAD:  djnz SLOOP
        ret

; On entrance, D,HL contains a 24-bit positive dividend and 
; E contains an 8-bit positive divisor. On exit, C contains an 
; 8-bit remainder and HL contains a 16-bit quotient. No test 
; is made to verify a correct 16-bit quotient. 
UDSLASH:
        ld b,0x10
DSLOOP: add hl,hl
        ld a,d
        adc d
        ld d,a
        jr c,OVFL      ; overflow: shifted D >= 256, always >= E
        sub e
        jr c,UDSKIP    ; borrow: can't subtract
        ld d,a
        inc l
        jr UDSKIP
OVFL:   sub e          ; no borrow possible
        ld d,a
        inc l
UDSKIP: djnz DSLOOP
        ld c,d
        ret

USSLASH:
        ld b,8
USLOOP: add hl,hl
        ld a,h
        sub e
        jp m,USSKIP
        inc l
        ld h,a
USSKIP: djnz USLOOP
        ld c,h
        ld h,b
        ret


; DE - address
; BC - size
SAVEFILE:
        LD HL, DE          ; HL must point to the start
        di
        CALL 1474          ; call ROM SAVE routine (0x05C2)
        ei
        ret

; DE - address
LOADFILE:
        LD BC, 0           ; BC = 0 normally for default loading
        LD HL, 0           ; HL unused
        di
        CALL 1367          ; call ROM LOAD routine (0x0557)
        ei
        ret
