*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb563-validate-value-format5-no-connective
*> rules: [GR-13.18.63.4-24, SR-13.18.63.3-39, GR-13.16.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB563 - the CONNECTIVE-LESS spelling of the §2023:13.18.63 format-5 content-validation entry.
*> The printed Format 5 (rendered from the PDF, page 546 = printed 516) brackets the connective:
*> `{ VALUE | VALUES } { literal-5 [ THROUGH literal-6 ] } ... [ IN alphabet-name-1 ] [ IS | ARE ]
*> { INVALID | VALID } [ WHEN condition-1 ]` - so `VALUES 10 THRU 20 VALID.` is the standard's own spelling
*> (SR39: the word ARE "may be specified"), not a vendor one.
*> A named content-validation entry is also an ordinary condition-name (§2023:13.16.4 GR4: "the condition-name
*> has the same meaning as in Format 3 and may be used in the same way"): F is 15, inside 10 THRU 20, so F-OK
*> is true and the program displays YES.
*> WHY IT EXISTS: PB563 measured the connective-less entry compiling with no diagnostic and a reference to the
*> condition-name then leaking `error CS0103: The name 'VALIDL' does not exist in the current context` out of
*> Roslyn. The cause was VALID sitting as an UNGUARDED cobolWord alternative while 8.9 reserves it, so the
*> greedy VALUE operand loop ate it as a constant-name; kb/Work PB693 made the 8.9 reservation gate DERIVED
*> (`{userWordHere("VALID")}?`). The condition-name is REFERENCED on purpose: that is the half that reached
*> the backend.
*> 2002+ ONLY: below COBOL-2002 VALID is an ordinary user-defined word (8.9), so `VALUES 10 THRU 20 VALID.`
*> is an ordinary syntax error there (COBOL1639, "the VALUE operand 'VALID' is not a literal").
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB563NC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 9(2) VALUE 15.
   88 F-OK VALUES 10 THRU 20 VALID.
PROCEDURE DIVISION.
MAIN-P.
    IF F-OK
       DISPLAY "YES"
    END-IF.
    GOBACK.
END PROGRAM NEGPB563NC.
*>--- test
*> id: a42-screen-value
*> rules: [SR-13.18.63.3-15, GR-13.18.63.4-10]
*> portable: unverified
*>---
      *> ISO 13.18.63 - the VALUE clause of a screen description entry
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 VALUE "HI".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb586_level88_range_boundaries
*> rules: [SR-13.18.63.3-2]
*> accept: [85]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 13.18.63.3 SR2/SR3 (ALL FORMATS; kb/Work PB586): a level-88 literal shall be a
      *> permissible value in its conditional variable's PICTURE range (13.18.63.4 GR19). The BOUNDARY values are
      *> exactly representable and must stay legal: -99.9 and 99.9 for S9(2)V9 (SR3: a signed subject takes a
      *> negative literal), 99 for 9(2), and zero.
      *> WHY EACH LINE CAN FAIL:
      *>   LOW=     Y - W holds -99.9, the range's low end (14.7.8: the range is inclusive).
      *>   HIGH=    Y - W holds 99.9, its high end.
      *>   ZERO=    Y - W holds 0, which is also in C-ALL: YY.
      *>   TOP=     Y - U holds 99, U-TOP's single value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB586RBPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(2)V9.
           88 C-ALL VALUE -99.9 THRU 99.9.
           88 C-Z VALUE 0.
       01 U PIC 9(2).
           88 U-TOP VALUE 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -99.9 TO W
           IF C-ALL DISPLAY "LOW=Y" ELSE DISPLAY "LOW=N" END-IF
           MOVE 99.9 TO W
           IF C-ALL DISPLAY "HIGH=Y" ELSE DISPLAY "HIGH=N" END-IF
           MOVE 0 TO W
           IF C-ALL AND C-Z DISPLAY "ZERO=YY" ELSE DISPLAY "ZERO=N" END-IF
           MOVE 99 TO U
           IF U-TOP DISPLAY "TOP=Y" ELSE DISPLAY "TOP=N" END-IF
           EXIT PROGRAM.
END PROGRAM PB586RBPOS.
*>--- test
*> id: pb4113-value-comp5-above-container-band
*> rules: [SR-13.18.63.3-2, DOC-A.1-208]
*> portable: unverified
*>---
*> kb/Work PB4113, the refused side of pb4113_value_comp5_container_range. 13.18.63.3 SR2 holds a numeric VALUE literal to
*> "the range indicated by the PICTURE clause or the USAGE clause", and for COMP-5 the range is the container's
*> (docs/CONFORMANCE.md DOC-A.1-208), so each entry below is one past an edge of its band: PIC 9(4) COMP-5 (2 bytes) 65536,
*> PIC S9(4) COMP-5 32768 and -32769, PIC 9(2) COMP-5 (1 byte) 256, PIC S99V99 COMP-5 327.68 (the band at the PICTURE's
*> two places is -327.68 through 327.67), and a level-88 entry VALUE 65536 THRU 70000 over a 2-byte item. Each is refused
*> with the USAGE range named.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4113ABOVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC 9(4) COMP-5 VALUE 65536.
01 A2 PIC S9(4) COMP-5 VALUE 32768.
01 A3 PIC S9(4) COMP-5 VALUE -32769.
01 A4 PIC 9(2) COMP-5 VALUE 256.
01 A5 PIC S99V99 COMP-5 VALUE 327.68.
01 B1 PIC 9(4) COMP-5.
   88 TOO-BIG VALUE 65536 THRU 70000.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb4113-value-comp5-trailing-digits
*> rules: [SR-13.18.63.3-2, DOC-A.1-208]
*> portable: unverified
*>---
*> kb/Work PB4113, the trailing side of pb4113_value_comp5_container_range. 13.18.63.3 SR2: the values specified "shall be
*> representable exactly in the subject of the entry, without truncation of leading or trailing nonzero digits". The
*> container widens only the LEADING side of a COMP-5 item's range; the PICTURE's scale still fixes how many places it
*> stores, so 1.234 in PIC S99V99 COMP-5 truncates a trailing nonzero digit and is refused, as it is for any
*> numeric item of that PICTURE.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4113TRAIL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC S99V99 COMP-5 VALUE 1.234.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb4113_value_comp5_container_range
*> rules: [SR-13.18.63.3-2, DOC-A.1-208]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB4113. ISO 1989:2023 13.18.63.3 SR2: "If the category of the subject of the entry is numeric, all literals in
*> the VALUE clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or
*> the USAGE clause." COMP-5 is a WiseOwl COBOL extension (4.2.10) whose range comes from its USAGE: docs/CONFORMANCE.md
*> DOC-A.1-208 bounds the value by the native two's-complement range of the byte width, never by the PICTURE's digit
*> count, so a VALUE literal is admitted exactly where a MOVE, an arithmetic store and SET of an 88 admit it. The
*> container of a PICTURE is the smallest of 1, 2, 4, 8 and 16 bytes that holds its digits (DOC-A.1-205), so:
*>   PIC 9(4) COMP-5 (2 bytes, unsigned) holds 0 through 65535, and 65535 is admitted; PIC S9(4) COMP-5 holds -32768
*>   through 32767 (both edges are admitted); PIC 9(2) COMP-5 (1 byte) holds 255; PIC S99V99 COMP-5 holds -327.68
*>   through 327.67 (the container's band at the PICTURE's scale, two places); PIC PP99 COMP-5 (1 byte, scale 4) holds
*>   0 through .0255; PIC 9(9) COMP-5 (4 bytes) holds 4294967295 and PIC 9(18) COMP-5 (8 bytes) 18446744073709551615.
*> The level-88 entries ride the same screen (13.18.63.3 formats 2 and 3 share SR2): BIG VALUE 10000 THRU 65535 is true
*> for B1 = 40000, SET LIT TO FALSE stores the WHEN SET TO FALSE literal 65534 (format 3), and the table element value
*> (format 2) is stored in every occurrence. Every value is read back
*> through a comparison, which is edition-independent, and every line prints OK. COBOL-85 limits a literal to 18 digits
*> (the 20-digit literal of A9 needs 2002), so the test starts there. The refused neighbours, one past each edge, are pb4113-value-comp5-above-container-band and pb4113-value-comp5-trailing-digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4113RUN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC 9(4) COMP-5 VALUE 65535.
01 A2 PIC S9(4) COMP-5 VALUE -32768.
01 A3 PIC S9(4) COMP-5 VALUE 32767.
01 A4 PIC 9(2) COMP-5 VALUE 255.
01 A5 PIC S99V99 COMP-5 VALUE -327.68.
01 A6 PIC S99V99 COMP-5 VALUE 327.67.
01 A7 PIC PP99 COMP-5 VALUE .0255.
01 A8 PIC 9(9) COMP-5 VALUE 4294967295.
01 A9 PIC 9(18) COMP-5 VALUE 18446744073709551615.
01 B1 PIC 9(4) COMP-5 VALUE 40000.
   88 BIG VALUE 10000 THRU 65535.
   88 PEAK VALUE 65535.
01 B2 PIC 9(4) COMP-5 VALUE 1.
   88 LIT VALUE 65535 WHEN SET TO FALSE 65534.
01 T1.
   05 E1 PIC 9(4) COMP-5 OCCURS 3 VALUE 65000.
PROCEDURE DIVISION.
MAIN-PARA.
    IF A1 = 65535 DISPLAY "A1 OK" END-IF
    IF A2 = -32768 DISPLAY "A2 OK" END-IF
    IF A3 = 32767 DISPLAY "A3 OK" END-IF
    IF A4 = 255 DISPLAY "A4 OK" END-IF
    IF A5 = -327.68 DISPLAY "A5 OK" END-IF
    IF A6 = 327.67 DISPLAY "A6 OK" END-IF
    IF A7 = .0255 DISPLAY "A7 OK" END-IF
    IF A8 = 4294967295 DISPLAY "A8 OK" END-IF
    IF A9 = 18446744073709551615 DISPLAY "A9 OK" END-IF
    IF BIG DISPLAY "BIG OK" END-IF
    SET PEAK TO TRUE
    IF B1 = 65535 DISPLAY "PEAK OK" END-IF
    SET LIT TO FALSE
    IF B2 = 65534 DISPLAY "FALSE OK" END-IF
    IF E1 (1) = 65000 AND E1 (2) = 65000 AND E1 (3) = 65000 DISPLAY "E1 OK" END-IF
    GOBACK.
END PROGRAM PB4113RUN.
*>--- test
*> id: pb556_condition_formats_stay_legal_at_88
*> rules: [SR-13.18.63.3-33]
*> accept: [85]
*> portable: unverified
*>---
      *> kb/Work PB556 - the POSITIVE half of ISO 13.18.63.3 SR33, "Formats 3 and 5 may be specified only when
      *> the level-number of the subject of the entry is 88." A screen that rejects a phrase at the wrong level
      *> is only correct if it still ACCEPTS it at the right one, and the three negatives that pin the rejection
      *> (tests/conformance/negative/pb556-value-*) cannot see an over-reject. This is that half.
      *>
      *> The expected values are COMPUTED FROM THE RULES, not measured:
      *>   A  14.7.8 determines the range: `88 X-LOW VALUE 1 THRU 5` is true for a conditional variable holding
      *>      any value from 1 to 5 inclusive, and 8.8.4.5.3 GR3 makes the condition-name condition true when
      *>      "one of the values corresponding to condition-name-1 equals the value of its associated
      *>      conditional variable". X holds 3, so X-LOW is TRUE and X-HIGH (6 THRU 9) is FALSE.
      *>   B  a multi-VALUE list is a set of singletons by the same GR3: Y holds "BB", which is one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB556-SR33-AT-88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
          88 X-LOW VALUE 1 THRU 5.
          88 X-HIGH VALUE 6 THRU 9.
       01 Y PIC XX VALUE "BB".
          88 Y-SET VALUE "AA" "BB" "CC".
       PROCEDURE DIVISION.
           PB4305-LEAD.
           IF X-LOW DISPLAY "X-LOW-TRUE" ELSE DISPLAY "X-LOW-FALSE" END-IF
           IF X-HIGH DISPLAY "X-HIGH-TRUE" ELSE DISPLAY "X-HIGH-FALSE" END-IF
           IF Y-SET DISPLAY "Y-SET-TRUE" ELSE DISPLAY "Y-SET-FALSE" END-IF
           EXIT PROGRAM.
END PROGRAM PB556-SR33-AT-88.
