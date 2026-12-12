*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: a42-display-screen-exception
*> rules: [FMT-14.9.11.2, GR-14.5.3.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.11.2 Format 2 (screen) - the UNPOSITIONED shape with the exception phrases (item 9). The printed
      *> format brackets the AT phrase and the [| ON EXCEPTION | NOT ON EXCEPTION |] group independently, so
      *> DISPLAY screen-name-1 ON EXCEPTION ... is Format 2 with no AT, LINE or COLUMN phrase.
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed, so the statement
      *> draws the named COBOL1707. Why it can fail: the exception phrases were bound to the positioning
      *> phrase, so this shape drew "unexpected 'ON'" (COBOL0307, then COBOL2269) and COBOL0901 for END-DISPLAY.
      *> ISO 14.5.3.3: no enclosing statement may take the phrases here, so they are this DISPLAY's.
      *> Witness for kb/Work PB1528.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42DSP3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           DISPLAY SG
               ON EXCEPTION DISPLAY "E"
               NOT ON EXCEPTION DISPLAY "N"
           END-DISPLAY.
           STOP RUN.
*>--- test
*> id: pb3505_display_comp5_beyond_picture_digits
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56; kb/Work PB3505, owner decision PB3467, which moves
      *> kb/Work R13's DISPLAY of a BinaryCapacity item to the option's other value) under
      *> `--numeric-display digits`, set for this test in wiseowl/options/: DISPLAY shows the
      *> PICTURE-DIGIT image of a COMP-5 item holding a value beyond its PICTURE, the value modulo
      *> 10^digits, as before the option existed. The default form shows the whole value
      *> (pb3505_display_numeric_container_widths); the full value stays reachable here through the
      *> spec-fixed MOVE (§2023:14.9.25.4 GR6 a: PIC 9(20) holds all twenty digits).
      *>
      *> EXPECTED: 18446744073709551615 is twenty digits; the item's PICTURE 9(18) keeps the low
      *> eighteen, 446744073709551615; the MOVE to PIC 9(20) keeps the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(18) COMP-5.
       01 BIG PIC 9(20).
       PROCEDURE DIVISION.
           MOVE 18446744073709551615 TO W
           DISPLAY W
           MOVE W TO BIG
           DISPLAY BIG.
           GOBACK.
END PROGRAM PB3505R.
*>--- test
*> id: pb3505_display_numeric_container_widths
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56, docs/CONFORMANCE.md DOC-A.1-56; kb/Work PB3505, owner
      *> decision PB3467) under the default `--numeric-display decimal`: a BINARY-CAPACITY item
      *> (COMP-5, BINARY-CHAR / -SHORT / -LONG / -DOUBLE) holds any value of its CONTAINER
      *> (Annex A.1 item 208, docs/CONFORMANCE.md DOC-A.1-208: COMP-5 owns its full container range), past its PICTURE's digit count, so DISPLAY shows the
      *> container's digit positions - the decimal digits of the largest unsigned value of 1, 2, 4 and
      *> 8 bytes: 3, 5, 10 and 20, signed or unsigned - and never a value cut to its PICTURE
      *> (the digit image of `--numeric-display digits` cuts it; that is pinned by
      *> pb3505_display_comp5_beyond_picture_digits).
      *>
      *> EXPECTED VALUES from the container widths, not observed: BINARY-CHAR is one byte (3 digits),
      *> BINARY-SHORT two (5), BINARY-LONG four (10), BINARY-DOUBLE eight (20); PIC 9(3) COMP-5 is a
      *> two-byte container (5 digits) and holds 12345; PIC S9(2)V9 COMP-5 holds 300.0 as 3000 in its
      *> two bytes and shows its point at the scale. A signed item shows its sign, '+' when positive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC USAGE BINARY-CHAR VALUE -5.
       01 BCU USAGE BINARY-CHAR UNSIGNED VALUE 200.
       01 BS USAGE BINARY-SHORT VALUE -300.
       01 BSU USAGE BINARY-SHORT UNSIGNED VALUE 60000.
       01 BL USAGE BINARY-LONG VALUE -70000.
       01 BLU USAGE BINARY-LONG UNSIGNED VALUE 70000.
       01 BD USAGE BINARY-DOUBLE VALUE -5000000000.
       01 BDU USAGE BINARY-DOUBLE UNSIGNED VALUE 18446744073709551615.
       01 C5 PIC 9(3) COMP-5 VALUE 7.
       01 C5B PIC 9(3) COMP-5 VALUE 0.
       01 C5S PIC S9(2)V9 COMP-5 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BC=" BC "|"
           DISPLAY "BCU=" BCU "|"
           DISPLAY "BS=" BS "|"
           DISPLAY "BSU=" BSU "|"
           DISPLAY "BL=" BL "|"
           DISPLAY "BLU=" BLU "|"
           DISPLAY "BD=" BD "|"
           DISPLAY "BDU=" BDU "|"
           DISPLAY "C5=" C5 "|"
           MOVE 12345 TO C5B
           DISPLAY "C5B=" C5B "|"
           COMPUTE C5S = 300
           DISPLAY "C5S=" C5S "|"
           COMPUTE C5S = -300
           DISPLAY "C5S=" C5S "|"
           GOBACK.
END PROGRAM PB3505W.
*>--- test
*> id: pb3505_display_numeric_decimal_comma
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [85, 2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56; kb/Work PB3505, owner decision PB3467) under the default
      *> `--numeric-display decimal` and DECIMAL-POINT IS COMMA: the separator of the shown value is
      *> the PROGRAM'S, the comma, exactly as a numeric literal's is (§2023:12.3.7.4 GR14 a: the comma is
      *> "the character written in numeric literals to represent the decimal separator"; DISPLAY of a
      *> literal shows it as written, kb/Work PB1643). Expected values from the declarations:
      *> -1,5 in S9(3)V99 is -001,50; 1,5 in 9(3)V99 COMP is 001,50; a V9(3) item holding ,5 shows
      *> ,500; an integer item has no separator. The literal leg is
      *> pb5074_display_decimal_comma_literal: COBOL-85 displays an unsigned
      *> integer literal only (1985 VI.6.10.3 SR2; kb/Work PB5074).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DC PIC S9(3)V99 VALUE -1,5.
       01 DCU PIC 9(3)V99 COMP VALUE 1,5.
       01 DV PIC V9(3) VALUE ,5.
       01 DI PIC S9(3) VALUE -1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DC=" DC "|"
           DISPLAY "DCU=" DCU "|"
           DISPLAY "DV=" DV "|"
           DISPLAY "DI=" DI "|"
           EXIT PROGRAM.
END PROGRAM PB3505C.
*>--- test
*> id: pb3505_display_numeric_decimal_form
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 - "Any conversion of data required between literal-1 or the data item
      *> referenced by identifier-1 and the device is defined by the implementor" (Annex A.1 item 56,
      *> docs/CONFORMANCE.md DOC-A.1-56; kb/Work PB3505, owner decision PB3467).
      *>
      *> THE DETERMINATION PINNED HERE: under the default `--numeric-display decimal`, DISPLAY shows a
      *> numeric item as a reader writes its value: the digit positions the PICTURE declares, the
      *> decimal point at the scale's place, the zeros a P scaling stands for, and a SIGNED item's
      *> sign as a leading + or - character (a SIGN TRAILING SEPARATE item shows it trailing, where
      *> the program put it). The alternative, the digit image, is pinned by
      *> wiseowl/cases/14.9.11-DISPLAY/pb3505_display_numeric_digits_form.
      *> The latitude is the same at every edition, so every edition's suite accepts this program.
      *>
      *> EXPECTED VALUES are derived from the determination and the declarations, not observed:
      *> each line names its item, and the value is the PICTURE's positions filled with the VALUE.
      *> Three things keep the form from being a coincidence of one item: the SCALE (U1, V1, V2, PP1,
      *> PP3), the SIGN in each of its five presentations (S1P/S1N overpunch, SLEAD, SLS, STS, the
      *> COMP and COMP-3 usages that have no zoned overpunch at all), and the operands the form must
      *> NOT reach: the edited item ED, the group G (its storage image, §2023:14.9.25.4 GR4's characters)
      *> and the literals, which are shown as written (DOC-A.1-56, kb/Work PB1643).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1P PIC S9(5)V99 VALUE 12.5.
       01 S1N PIC S9(5)V99 VALUE -12.5.
       01 I1P PIC S9(3) VALUE 5.
       01 I1N PIC S9(3) VALUE -5.
       01 I1Z PIC S9(3) VALUE 0.
       01 U3 PIC 9(3) VALUE 7.
       01 SLEAD PIC S9(3)V99 SIGN LEADING VALUE -1.5.
       01 SLS PIC S9(3)V99 SIGN LEADING SEPARATE VALUE -1.5.
       01 STS PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE -1.5.
       01 STSP PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE 1.5.
       01 C1 PIC 9(3)V99 COMP VALUE 1.5.
       01 C1S PIC S9(3)V99 COMP VALUE -1.5.
       01 C3 PIC 9(3)V99 COMP-3 VALUE 1.5.
       01 C3S PIC S9(3)V99 COMP-3 VALUE -1.5.
       01 PP1 PIC 9(3)PP VALUE 1200.
       01 PP3 PIC PP9(3) VALUE 0.00123.
       01 V1 PIC V9(3) VALUE 0.5.
       01 V2 PIC 9V9(3) VALUE 0.5.
       01 ED PIC ZZ9.99.
       01 G.
          05 GA PIC 9(3)V99 VALUE 1.5.
          05 GB PIC S9(3) VALUE -5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12.5 TO ED
           DISPLAY "U1=" U1 "|"
           DISPLAY "S1P=" S1P "|"
           DISPLAY "S1N=" S1N "|"
           DISPLAY "I1P=" I1P "|"
           DISPLAY "I1N=" I1N "|"
           DISPLAY "I1Z=" I1Z "|"
           DISPLAY "U3=" U3 "|"
           DISPLAY "SLEAD=" SLEAD "|"
           DISPLAY "SLS=" SLS "|"
           DISPLAY "STS=" STS "|"
           DISPLAY "STSP=" STSP "|"
           DISPLAY "C1=" C1 "|"
           DISPLAY "C1S=" C1S "|"
           DISPLAY "C3=" C3 "|"
           DISPLAY "C3S=" C3S "|"
           DISPLAY "PP1=" PP1 "|"
           DISPLAY "PP3=" PP3 "|"
           DISPLAY "V1=" V1 "|"
           DISPLAY "V2=" V2 "|"
           DISPLAY "ED=" ED "|"
           DISPLAY "G=" G "|"
           DISPLAY "GA=" GA " GB=" GB "|"
           DISPLAY "LIT=" 12.50 " " -5 " " 0.5 " " ZERO "|"
           DISPLAY U1 NO ADVANCING
           DISPLAY S1N
           GOBACK.
END PROGRAM PB3505D.
*>--- test
*> id: pb3505_display_numeric_digits_form
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56, docs/CONFORMANCE.md DOC-A.1-56; kb/Work PB3505, owner
      *> decision PB3467) under the NON-DEFAULT `--numeric-display digits`, set for this test in
      *> wiseowl/options/: DISPLAY shows a numeric item's DIGIT IMAGE, the digits as stored with
      *> no decimal point (it is implied) and an unseparated sign over-punched onto a digit by the
      *> default `--sign-encoding ibm`: positive 0-9 are "{ABCDEFGHI" and negative 0-9 "}JKLMNOPQR",
      *> the sign taking the LAST digit position (the FIRST under SIGN LEADING). The declarations are
      *> the default-form test's (pb3505_display_numeric_decimal_form) so the two outputs read side by
      *> side, which is what makes the OPTION, rather than the program, the thing under test.
      *>
      *> EXPECTED VALUES are derived from the determination and the declarations, not observed:
      *> 12.5 in 9(5)V99 is the seven digits 0001250; +12.5 and -12.5 in S9(5)V99 end in the table
      *> position of their last digit 0 ("{" and "}"); +5 and -5 in S9(3) are 00 and the table
      *> position 5 ("E" and "N"); SLEAD fuses onto the FIRST digit; SLS and STS carry the separate
      *> character '+'/'-' (GR6 b) of the SIGN clause, where the program put it; a COMP or COMP-3
      *> item has no zoned overpunch, so its signed image is a leading '-' only when negative; a P
      *> scaling shows only the stored digits (1200 in 9(3)PP is stored as 012).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1P PIC S9(5)V99 VALUE 12.5.
       01 S1N PIC S9(5)V99 VALUE -12.5.
       01 I1P PIC S9(3) VALUE 5.
       01 I1N PIC S9(3) VALUE -5.
       01 I1Z PIC S9(3) VALUE 0.
       01 U3 PIC 9(3) VALUE 7.
       01 SLEAD PIC S9(3)V99 SIGN LEADING VALUE -1.5.
       01 SLS PIC S9(3)V99 SIGN LEADING SEPARATE VALUE -1.5.
       01 STS PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE -1.5.
       01 STSP PIC S9(3)V99 SIGN TRAILING SEPARATE VALUE 1.5.
       01 C1 PIC 9(3)V99 COMP VALUE 1.5.
       01 C1S PIC S9(3)V99 COMP VALUE -1.5.
       01 C3 PIC 9(3)V99 COMP-3 VALUE 1.5.
       01 C3S PIC S9(3)V99 COMP-3 VALUE -1.5.
       01 PP1 PIC 9(3)PP VALUE 1200.
       01 PP3 PIC PP9(3) VALUE 0.00123.
       01 V1 PIC V9(3) VALUE 0.5.
       01 V2 PIC 9V9(3) VALUE 0.5.
       01 ED PIC ZZ9.99.
       01 G.
          05 GA PIC 9(3)V99 VALUE 1.5.
          05 GB PIC S9(3) VALUE -5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12.5 TO ED
           DISPLAY "U1=" U1 "|"
           DISPLAY "S1P=" S1P "|"
           DISPLAY "S1N=" S1N "|"
           DISPLAY "I1P=" I1P "|"
           DISPLAY "I1N=" I1N "|"
           DISPLAY "I1Z=" I1Z "|"
           DISPLAY "U3=" U3 "|"
           DISPLAY "SLEAD=" SLEAD "|"
           DISPLAY "SLS=" SLS "|"
           DISPLAY "STS=" STS "|"
           DISPLAY "STSP=" STSP "|"
           DISPLAY "C1=" C1 "|"
           DISPLAY "C1S=" C1S "|"
           DISPLAY "C3=" C3 "|"
           DISPLAY "C3S=" C3S "|"
           DISPLAY "PP1=" PP1 "|"
           DISPLAY "PP3=" PP3 "|"
           DISPLAY "V1=" V1 "|"
           DISPLAY "V2=" V2 "|"
           DISPLAY "ED=" ED "|"
           DISPLAY "G=" G "|"
           DISPLAY "GA=" GA " GB=" GB "|"
           DISPLAY "LIT=" 12.50 " " -5 " " 0.5 " " ZERO "|"
           DISPLAY U1 NO ADVANCING
           DISPLAY S1N
           GOBACK.
END PROGRAM PB3505G.
*>--- test
*> id: pb3505_display_numeric_views
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [85, 2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56; kb/Work PB3505, owner decision PB3467) under the default
      *> `--numeric-display decimal`: ONE storage, ONE form. A numeric item shows the same text whether it
      *> is read through its own description, through a REDEFINES description of the same storage
      *> (§2023:13.18.44.4 GR2: either data-name references the storage area), as a table element or after
      *> a MOVE into the character view of its group; the alphanumeric view of the same storage is
      *> NOT a numeric item and shows the stored characters.
      *>
      *> EXPECTED VALUES from the declarations, not observed: -12.5 in S9(5)V99 is -00012.50 whether
      *> it is stored zoned (BASE, BR) or packed (PK, PKR), and in S9(4)V9 COMP -0012.5; the
      *> alphanumeric view BASE-S shows the seven stored characters: -12.5 is the digits 0001250
      *> with the sign over-punched on the last digit, a 0 made negative, which the default sign
      *> encoding writes "}" (DOC-A.1-177), so 000125}; a table element is
      *> 1.25 in 9V99 and an element of S9(3) holding -7 is -007; the group REC shows its stored
      *> characters 00150 and -005 (SIGN LEADING SEPARATE); after MOVE "00250-007" TO the character
      *> view of REC, RA is 002.50 and RB is -007.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3505V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BASE PIC S9(5)V99 VALUE -12.5.
       01 BASE-R REDEFINES BASE.
          05 BR PIC S9(5)V99.
       01 BASE-S REDEFINES BASE PIC X(7).
       01 PK PIC S9(5)V99 COMP-3 VALUE -12.5.
       01 PK-R REDEFINES PK.
          05 PKR PIC S9(5)V99 COMP-3.
       01 TBL.
          05 EL PIC 9V99 OCCURS 3 VALUE 1.25.
       01 TBL2.
          05 EL2 PIC S9(3) OCCURS 2 VALUE -7.
       01 I PIC 9 VALUE 2.
       01 BN PIC S9(4)V9 COMP VALUE -12.5.
       01 BN-R REDEFINES BN.
          05 BNR PIC S9(4)V9 COMP.
       01 REC.
          05 RA PIC 9(3)V99 VALUE 1.5.
          05 RB PIC S9(3) SIGN LEADING SEPARATE VALUE -5.
       01 RECX REDEFINES REC PIC X(9).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE=" BASE "|" BR "|" BASE-S "|"
           DISPLAY "PK=" PK "|" PKR "|"
           DISPLAY "EL=" EL (1) "|" EL (I) "|" EL (3) "|"
           DISPLAY "EL2=" EL2 (I) "|"
           DISPLAY "BN=" BN "|" BNR "|"
           DISPLAY "REC=" RA " " RB "|" REC "|"
           MOVE "00250-007" TO RECX
           DISPLAY "RECX=" RA " " RB "|"
           ADD 1 TO EL (1)
           DISPLAY "EL1=" EL (1) "|"
           EXIT PROGRAM.
END PROGRAM PB3505V.
*>--- test
*> id: pb5074_display_decimal_comma_literal
*> rules: [GR-14.9.11.4-1, DOC-A.1-56]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 item 56; kb/Work PB3505, PB1643): under DECIMAL-POINT IS
      *> COMMA a numeric literal is shown as written, its separator the program's comma. COBOL-85 refuses
      *> the literal (1985 VI.6.10.3 SR2: "an unsigned integer"; kb/Work PB5074), so the case runs from
      *> 2002, where the literal of a DISPLAY has no such rule. Expected: LIT=12,50|.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074DC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "LIT=" 12,50 "|"
           GOBACK.
END PROGRAM PB5074DC.
*>--- test
*> id: pb3514_function_result_digits_form
*> rules: [GR-14.9.11.4-1, DOC-A.1-92, DOC-A.1-56]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR1 (Annex A.1 items 56 and 92, docs/CONFORMANCE.md DOC-A.1-92; kb/Work PB3514) under the
      *> NON-DEFAULT `--numeric-display digits`, set for this test in wiseowl/options/. The option selects DISPLAY's
      *> DIGIT IMAGE for a numeric ITEM (pb3505_display_numeric_digits_form); a numeric FUNCTION's returned value then keeps
      *> DOC-A.1-92's LITERAL form - the significant digits with no padding, a leading `-` when negative and the scale's
      *> fraction digits - which is the form MOVE, STRING and the comparisons give it in every mode. The default form
      *> (pb3514_function_result_device_form*) shows the same calls by the description of their temporaries. Expected values
      *> are the literal form of each value: ABS(S1) is 12.50, MAX(U1 S1) 12.50, INTEGER(S1) -13, ORD("A") 66,
      *> NUMVAL("12.50") 12.50, SQRT(4) 2, LENGTH of a 3-character run-time item 3; the item lines are the digit image
      *> (0001250, and the signed -12.5 over-punched, `000125}`).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3514G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(5)V99 VALUE 12.5.
       01 S1 PIC S9(5)V99 VALUE -12.5.
       01 CHR PIC X VALUE "A".
       01 N PIC 9 VALUE 3.
       01 VG.
          05 VE PIC X OCCURS 1 TO 9 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "ITEM-U=" U1 "|"
           DISPLAY "ITEM-S=" S1 "|"
           DISPLAY "ABS=" FUNCTION ABS(S1) "|"
           DISPLAY "ABS-U=" FUNCTION ABS(U1) "|"
           DISPLAY "MAX=" FUNCTION MAX(U1 S1) "|"
           DISPLAY "MIN=" FUNCTION MIN(U1 S1) "|"
           DISPLAY "INTEGER=" FUNCTION INTEGER(S1) "|"
           DISPLAY "SUM=" FUNCTION SUM(U1 S1) "|"
           DISPLAY "ORD=" FUNCTION ORD(CHR) "|"
           DISPLAY "NUMVAL=" FUNCTION NUMVAL("12.50") "|"
           DISPLAY "DATE=" FUNCTION DATE-OF-INTEGER(1) "|"
           DISPLAY "SQRT=" FUNCTION SQRT(4) "|"
           DISPLAY "LENGTH-FIXED=" FUNCTION LENGTH(U1) "|"
           DISPLAY "LENGTH-VAR=" FUNCTION LENGTH(VG) "|"
           DISPLAY "HIGH=" FUNCTION HIGHEST-ALGEBRAIC(U1) "|"
           GOBACK.
END PROGRAM PB3514G.
*>--- test
*> id: a42-display-screen-minimal
*> rules: [SR-14.9.11.3-3, GR-14.9.11.4-12, GR-14.9.11.4-13, GR-14.9.11.4-14, GR-14.9.11.4-15, GR-14.9.11.4-16, GR-14.9.11.4-17, GR-14.9.11.4-18, GR-14.9.11.4-19, FMT-14.9.11.2]
*> portable: unverified
*>---
      *> ISO 14.9.11 - DISPLAY format 2 (screen), item 9 - the MINIMAL shape, which used to PRINT the screen record
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42DSP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           DISPLAY SG END-DISPLAY.
           STOP RUN.
*>--- test
*> id: a42-display-screen-positioned
*> rules: [SR-14.9.11.3-3, GR-14.9.11.4-12, GR-14.9.11.4-13, GR-14.9.11.4-14, GR-14.9.11.4-15, GR-14.9.11.4-16, GR-14.9.11.4-17, GR-14.9.11.4-18, GR-14.9.11.4-19, FMT-14.9.11.2]
*> portable: unverified
*>---
      *> ISO 14.9.11 - DISPLAY format 2 with COLUMN only (item 9) - it used to bind as a THREE-operand device DISPLAY
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42DSP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           DISPLAY SG COLUMN 5 END-DISPLAY.
           STOP RUN.
