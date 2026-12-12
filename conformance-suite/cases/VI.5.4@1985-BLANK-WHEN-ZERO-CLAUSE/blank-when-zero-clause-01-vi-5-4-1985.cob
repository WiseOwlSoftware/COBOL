      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_y92
      *> rules: [1985-GR-VI.5.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.4.4 GR2 (cite.py --check OK): "When the BLANK WHEN ZERO
      *> clause is used for an item whose PICTURE is numeric, the category
      *> of the item is considered to be numeric edited." Numeric edited
      *> is class alphanumeric (§1985:IV, the class/category table), so a
      *> relation between WP (PIC 9(3) BLANK WHEN ZERO) and a numeric
      *> operand is NOT a numeric comparison: §1985:VI.6.3.1.1.2 (cite.py
      *> --check OK) "If one of the operands is specified as numeric, it
      *> must be an integer data item or an integer literal" and it is
      *> treated as moved to an alphanumeric item of its own size, then
      *> compared character by character, the shorter operand extended
      *> on the right with spaces. WN, the same PICTURE without the
      *> clause, is the numeric control. No operand is zero, so the
      *> blanking rule (GR1) plays no part.
      *> DERIVATION (WP and WN both hold 12, WP's image "012"):
      *>   WP = 12 : "012" vs "12" extended to "12 " -> unequal -> WP-NE
      *>   WN = 12 : algebraic 12 = 12                       -> WN-EQ
      *>   WP > 5  : "012" vs "5  ", '0' < '5'              -> WP-NOT-GT
      *>   WN > 5  : algebraic                               -> WN-GT
      *>   WP = WN : WN moved to 3 characters "012"         -> WP-WN-EQ
      *> A compiler that kept WP numeric prints WP-EQ and WP-GT.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Y92.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WP  PIC 9(3) BLANK WHEN ZERO.
       01  WN  PIC 9(3).
       01  WP-E PIC ZZ9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO WP.
           MOVE 12 TO WN.
           MOVE WP TO WP-E
           DISPLAY "WP=[" WP-E "]".
           IF WP = 12
           DISPLAY "WP-EQ" ELSE
           DISPLAY "WP-NE".
           IF WN = 12
           DISPLAY "WN-EQ" ELSE
           DISPLAY "WN-NE".
           IF WP > 5
           DISPLAY "WP-GT" ELSE
           DISPLAY "WP-NOT-GT".
           IF WN > 5
           DISPLAY "WN-GT" ELSE
           DISPLAY "WN-NOT-GT".
           IF WP = WN
           DISPLAY "WP-WN-EQ" ELSE
           DISPLAY "WP-WN-NE".
           EXIT PROGRAM.
       END PROGRAM G85Y92.
      *>--- test
      *> id: pb5771_blank_when_zero_relation_compares_characters_85
      *> rules: [1985-GR-VI.5.4.4-2, 1985-GR-VI.6.3.1.1.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5771 - at COBOL-85 a blanked BLANK WHEN ZERO item is
      *> a nonnumeric operand holding spaces. §1985:VI.5.4.4 GR1: "the
      *> item will contain nothing but spaces if the value of the item
      *> is zero"; GR2: "the category of the item is considered to be
      *> numeric edited", class alphanumeric, so a relation with a
      *> numeric operand is the nonnumeric comparison of
      *> §1985:VI.6.3.1.1.2 GR1: "the numeric operand is treated as
      *> though it were moved to an elementary alphanumeric data item
      *> of the same size as the numeric data item". 1985 has no rule
      *> that an all-spaces item is zero (that is §2023:13.18.8.4 GR3,
      *> new in 2023; pb509_blank_when_zero_relation is its witness).
      *> Why each leg can fail (the defect read the spaces as zero):
      *>   WP = WZ  "     " with "00000": NE (was EQ).
      *>   WP > WN  "     " with WN S9(5) -3 moved as "00003": a space
      *>            precedes "0" in the native sequence: NOT GT (was GT).
      *>   WP < WZ  "     " with "00000": LT.
      *>   WP = WE  "     " with WE ZZZ99 holding "   00": NE.
      *>   WX = WZ  the moved copy, an X(5) of spaces: NE (control).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5771BWZ85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WP  PIC 9(5) BLANK WHEN ZERO.
       01 WZ  PIC 9(5) VALUE 0.
       01 WN  PIC S9(5) VALUE -3.
       01 WE  PIC ZZZ99.
       01 WX  PIC X(5).
       01  WP-E PIC ZZZZ9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO WP.
           MOVE WP TO WX.
           MOVE 0 TO WE.
           MOVE WP TO WP-E
           DISPLAY "WP=[" WP-E "] WE=[" WE "]".
           IF WP = WZ
           DISPLAY "EQ" ELSE
           DISPLAY "NE".
           IF WP > WN
           DISPLAY "GT" ELSE
           DISPLAY "NOT GT".
           IF WP < WZ
           DISPLAY "LT" ELSE
           DISPLAY "NOT LT".
           IF WP = WE
           DISPLAY "E-EQ" ELSE
           DISPLAY "E-NE".
           IF WX = WZ
           DISPLAY "X-EQ" ELSE
           DISPLAY "X-NE".
           EXIT PROGRAM.
       END PROGRAM PB5771BWZ85.
      *>--- test
      *> id: 1985-SR-VI_5_4_3-1
      *> rules: [1985-SR-VI.5.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.4.3 SR1 (THE BLANK WHEN ZERO CLAUSE). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2405 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM PIC X(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5191-signed-numeric-blank-when-zero-85
      *> rules: [1985-SR-VI.5.4.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The item is S9(4) with BLANK WHEN ZERO, which the test reads as numeric edited
      *> holding no sign; the lint reads an S picture as a signed item whose operational sign is the implementor's
      *> (§1985:VI.5.12.4 GR4), and the test DISPLAYs it as it is ("Any conversion of data required between literal-1 or
      *> the data item referenced by identifier-1 and the device is defined by the implementor" (§2023:14.9.11.4 GR1)).
      *> The 2002 text refuses the entry.
      *>
      *> kb/Work PB5191 - §1985:VI.5.4.3 SR1: "The BLANK WHEN ZERO clause
      *> can be specified only for an elementary item whose PICTURE is
      *> specified as numeric or numeric edited" (cite.py: OK). S9(4) is
      *> a numeric PICTURE, and the only 1985 bar beside the clause is
      *> the asterisk (§1985:VI.5.9.3 SR7). §1985:VI.5.4.4 GR2 makes the
      *> item numeric edited; the S is not counted in its size, so it is
      *> four positions, and GR1 blanks it when its value is zero. A
      *> numeric edited item holds no sign: 0 -> four spaces, 12 and -12
      *> -> 0012. COBOL-2002 refuses the entry (§2002:13.16.38.2 SR18).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5191BZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC S9(4) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO N2.
           DISPLAY "[" N2 "]".
           MOVE 12 TO N2.
           DISPLAY "[" N2 "]".
           MOVE -12 TO N2.
           DISPLAY "[" N2 "]".
           EXIT PROGRAM.
       END PROGRAM PB5191BZ.
      *>--- test
      *> id: pb5850-report-element-blank-when-zero
      *> rules: [1985-SR-VI.5.4.3-1]
      *> accept: [85]
      *> output-file: {name: pb5850b.txt, expected: pb5850-report-element-blank-when-zero.exp}
      *>---
      *> The control of pb5850-report-group-blank-when-zero: BLANK WHEN
      *> ZERO on the elementary entry COLUMN 1 PIC 9(3) whose source is
      *> zero, so the item contains "nothing but spaces"
      *> (§1985:VI.5.4.4 GR1, cite.py --check: OK) and prints as three
      *> spaces; the literal X at column 5 follows, so the report line
      *> is four spaces then X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5850D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5850b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 Z PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DETL TYPE DETAIL.
          05 LINE 1.
             10 COLUMN 1 PIC 9(3) BLANK WHEN ZERO SOURCE Z.
             10 COLUMN 5 PIC X VALUE "X".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT. GENERATE DETL. TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5850D.
      *>--- test
      *> id: pb5850-report-group-blank-when-zero
      *> rules: [1985-SR-VI.5.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.4.3 SR1 (cite.py --check: OK): the BLANK WHEN ZERO
      *> clause "can be specified only for an elementary item";
      *> §1985:XIII.3.9.4 GR2 (cite.py --check: OK) makes the Report
      *> Writer's BLANK WHEN ZERO clause the Nucleus clause, and the
      *> group formats of §1985:XIII.3.9.2 print none. LINE 1 BLANK
      *> WHEN ZERO has a COLUMN entry below it, so it is a group entry
      *> and the program is refused with COBOL2247 (kb/Work PB5850); it
      *> compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5850C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5850b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 Z PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DETL TYPE DETAIL.
          05 LINE 1 BLANK WHEN ZERO.
             10 COLUMN 1 PIC 9(3) SOURCE Z.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT. GENERATE DETL. TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_4_3-2
      *> rules: [1985-SR-VI.5.4.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.5.4.3 SR2 (THE BLANK WHEN ZERO CLAUSE). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2405 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NUM PIC 9(4) USAGE IS COMPUTATIONAL BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W-NUM.
           DISPLAY "DONE".
           STOP RUN.
