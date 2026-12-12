      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-1
      *> rules: [1985-GR-IV.4.2.2.2.3-1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR1 (Literals). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ZEROTEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  WS-NUM   PIC 9(3) VALUE 123.
000700 01  WS-ALPHA PIC X(4) VALUE "ABCD".
000800 01  WS-ALP2  PIC X(3) VALUE "XYZ".
       01  WS-NUM-E PIC ZZ9.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     MOVE ZERO TO WS-NUM.
           MOVE WS-NUM TO WS-NUM-E
001200     DISPLAY WS-NUM-E.
001300     IF WS-NUM = ZERO
001400         DISPLAY "NUMERIC ZERO".
001500     MOVE ALL ZEROES TO WS-ALPHA.
001600     DISPLAY WS-ALPHA.
001700     MOVE ZEROS TO WS-ALP2.
001800     DISPLAY WS-ALP2.
001900     EXIT PROGRAM.
       END PROGRAM ZEROTEST.
      *>--- test
      *> id: g85_bf02_01
      *> rules: [1985-GR-IV.4.2.2.2.3-1, 1985-GR-IV.4.2.2.2.3-L2.2, 1985-GR-IV.4.2.2.2.3-L2.3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR1 - ZERO, ZEROS and ZEROES are the numeric
      *> value 0 (GR1-A, GR1-B, GR1-C, GR1-D) and one or more '0'
      *> characters of an alphanumeric item (GR1-E, GR1-F); a wrong value,
      *> a non-zero digit or a short fill fails the line.
      *> §1985:IV.4.2.2.2.3 GRL2.2 - a figurative constant other than ALL
      *> literal in DISPLAY (L22-A), STRING (L22-B) and UNSTRING (L22-C)
      *> is ONE character: a longer string widens the brackets, shifts
      *> the STRING result or swallows the empty UNSTRING field.
      *> §1985:IV.4.2.2.2.3 GRL2.3 - ALL literal not associated with a
      *> data item has the length of the literal (L23-A, L23-B): a repeat
      *> or a one-character cut fails the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM    PIC 9(3) VALUE 123.
       01  WS-ED     PIC ZZ9.
       01  WS-ALN    PIC X(4) VALUE "ABCD".
       01  WS-ALN5   PIC X(5) VALUE "ABCDE".
       01  WS-RES    PIC X(10).
       01  WS-SRC    PIC X(6) VALUE "AB  CD".
       01  WS-R1     PIC X(3) VALUE "***".
       01  WS-R2     PIC X(3) VALUE "***".
       01  WS-R3     PIC X(3) VALUE "***".
       01  WS-TALLY  PIC 99 VALUE 0.
       01  WS-NUM-E PIC ZZ9.
       01  WS-TALLY-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO WS-NUM.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "GR1-A " WS-NUM-E.
           MOVE 7 TO WS-NUM.
           ADD ZEROS TO WS-NUM.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "GR1-B " WS-NUM-E.
           MOVE ZEROES TO WS-ED.
           DISPLAY "GR1-C [" WS-ED "]".
           IF WS-NUM > ZERO
               DISPLAY "GR1-D GT"
           ELSE
               DISPLAY "GR1-D NOT-GT"
           END-IF.
           MOVE ZEROS TO WS-ALN.
           DISPLAY "GR1-E " WS-ALN.
           MOVE ALL ZERO TO WS-ALN5.
           DISPLAY "GR1-F " WS-ALN5.
           DISPLAY "L22-A [" ZERO "][" SPACE "][" QUOTES "]".
           MOVE ALL "." TO WS-RES.
           STRING "<" SPACES ">" ZEROS "<" DELIMITED BY SIZE
               INTO WS-RES.
           DISPLAY "L22-B " WS-RES.
           UNSTRING WS-SRC DELIMITED BY SPACES
               INTO WS-R1 WS-R2 WS-R3 TALLYING IN WS-TALLY.
           MOVE WS-TALLY TO WS-TALLY-E
           DISPLAY "L22-C [" WS-R1 "][" WS-R2 "][" WS-R3 "] "
               WS-TALLY-E.
           DISPLAY "L23-A [" ALL "AB" "]".
           DISPLAY "L23-B [" ALL "XYZ" "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0201.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-3
      *> rules: [1985-GR-IV.4.2.2.2.3-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR3 (Literals). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X(3).
       01  G PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           MOVE HIGH-VALUE TO F.
           IF F = ALL HIGH-VALUES
               DISPLAY "FILLED"
           ELSE
               DISPLAY "NOT FILLED".
           IF G NOT > F
               DISPLAY "HIGHEST"
           ELSE
               DISPLAY "NOT HIGHEST".
           EXIT PROGRAM.
       END PROGRAM HVTEST.
      *>--- test
      *> id: g85_bf03_01
      *> rules: [1985-GR-IV.4.2.2.2.3-3, 1985-GR-IV.4.2.2.2.3-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR3 - [ALL] HIGH-VALUE(S) is the character
      *> with the highest ordinal position in the program collating
      *> sequence; GR4 - [ALL] LOW-VALUE(S) the lowest. AL names every
      *> native character once (ordinals 1-65536), "M" first and "Q"
      *> last, so the program collating sequence (§1985:VI.4.4.4 GR5)
      *> makes LOW-VALUE "M" and HIGH-VALUE "Q": a compiler that used
      *> the native extremes, or ignored the clause, prints other
      *> characters on the LV/HV lines and fails the comparisons.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0301.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "M" 1 THRU 77 79 THRU 81 83 THRU 65536
               "Q".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X3 PIC X(3).
       01  Y3 PIC X(3) VALUE ALL HIGH-VALUES.
       01  Z3 PIC X(3) VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       P1.
           MOVE HIGH-VALUE TO X3.
           DISPLAY "HV=" X3.
           MOVE ALL LOW-VALUES TO X3.
           DISPLAY "LV=" X3.
           DISPLAY "HV1=" HIGH-VALUES " LV1=" LOW-VALUE.
           DISPLAY "VALUE-HV=" Y3 " VALUE-LV=" Z3.
           IF Y3 = ALL HIGH-VALUE
               DISPLAY "Y3-EQ-HV"
           ELSE
               DISPLAY "Y3-NE-HV".
           MOVE "ZZZ" TO X3.
           IF X3 < HIGH-VALUE
               DISPLAY "ZZZ-LT-HV"
           ELSE
               DISPLAY "ZZZ-NOT-LT-HV".
           MOVE "AAA" TO X3.
           IF X3 > LOW-VALUES
               DISPLAY "AAA-GT-LV"
           ELSE
               DISPLAY "AAA-NOT-GT-LV".
           EXIT PROGRAM.
       END PROGRAM G85BF0301.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-4
      *> rules: [1985-GR-IV.4.2.2.2.3-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR4 (Literals). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWVAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       01  Y PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       P1.
           MOVE LOW-VALUES TO X.
           IF X = LOW-VALUE
               DISPLAY "ALL-LOW"
           ELSE
               DISPLAY "NOT-ALL-LOW".
           IF X NOT > Y
               DISPLAY "NOT-GREATER"
           ELSE
               DISPLAY "GREATER".
           IF X NOT > SPACES
               DISPLAY "NOT-GREATER-SPACE"
           ELSE
               DISPLAY "GREATER-SPACE".
           EXIT PROGRAM.
       END PROGRAM LOWVAL.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-6
      *> rules: [1985-GR-IV.4.2.2.2.3-6]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR6 (Literals). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5).
       01  Y PIC X(4).
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "AB" TO X.
           DISPLAY X.
           MOVE ALL "XYZ" TO Y.
           DISPLAY Y.
           EXIT PROGRAM.
       END PROGRAM ALLLIT.
      *>--- test
      *> id: g85_bf03_09
      *> rules: [1985-GR-IV.4.2.2.2.3-6]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GR6 - ALL literal represents all or part of
      *> the string generated by successive concatenations of the
      *> characters of the literal; its length comes from context
      *> (the paragraph's length rules (1) and (3)). ALL "AB" to X(5)
      *> is ABABA, VALUE ALL "XYZ" on X(4) is XYZX, ALL "ABCD" to X(2)
      *> is AB (truncated from the right), a comparison with ALL "AB"
      *> repeats it to the item's size, and DISPLAY ALL "QZ" (not
      *> associated with an item) is the literal once. A compiler that
      *> padded with spaces or kept one copy fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0309.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5).
       01  X4 PIC X(4) VALUE ALL "XYZ".
       01  X2 PIC X(2).
       01  C6 PIC X(6) VALUE "ABABAB".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "AB" TO X5.
           DISPLAY "X5=[" X5 "]".
           DISPLAY "X4=[" X4 "]".
           MOVE ALL "ABCD" TO X2.
           DISPLAY "X2=[" X2 "]".
           IF C6 = ALL "AB"
               DISPLAY "C6-EQ"
           ELSE
               DISPLAY "C6-NE".
           IF X5 = ALL "AB"
               DISPLAY "X5-EQ"
           ELSE
               DISPLAY "X5-NE".
           DISPLAY "D=[" ALL "QZ" "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0309.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-L2_1
      *> rules: [1985-GR-IV.4.2.2.2.3-L2.1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GRL2.1 (Literals). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE ALL "XY".
       01  B PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "AB" TO B.
           DISPLAY A.
           DISPLAY B.
           IF B = ALL "AB" DISPLAY "EQ" ELSE DISPLAY "NE".
           EXIT PROGRAM.
       END PROGRAM FIGCON.
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2_3-L2_3
      *> rules: [1985-GR-IV.4.2.2.2.3-L2.3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 GRL2.3 (Literals). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" ALL "AB" "]".
           EXIT PROGRAM.
       END PROGRAM FIGALL.
      *>--- test
      *> id: pb5924-nonnumeric-literal-160-85
      *> rules: [1985-SR-IV.4.2.2.2.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.2.1 (cite.py: OK): "nonnumeric literals of 1 through 160 characters in length"
      *> A 160-character nonnumeric literal, continued across lines,
      *> moves whole: its 160th character stands beside the marker.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NNL160.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  L160          PIC X(160).
           05  MARK          PIC X VALUE "*".
       01  L1                PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1234567890123456789012345678901234567890123456789012345
      -    "678901234567890123456789012345678901234567890123456789012345
      -    "678901234567890123456789012345678901234567890" TO L160.
           DISPLAY G.
           MOVE "Z" TO L1.
           DISPLAY L1 "|".
           EXIT PROGRAM.
       END PROGRAM NNL160.
      *>--- test
      *> id: g85_bf01_02
      *> rules: [1985-SR-IV.4.2.2.2.2-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.2 SR3 - one decimal point, an assumed decimal
      *> point, anywhere but rightmost; no point means an integer; and a
      *> literal formed as a numeric literal but enclosed in quotation
      *> marks is a nonnumeric literal.
      *> PT-1..PT-3: the point leftmost, inside, and absent; each value
      *> lands at the receiving item's decimal point (fails if the point
      *> is not taken as the assumed decimal point, or if a literal with
      *> no point is not read as an integer).
      *> INT-1: an integer literal is a legal operand against an
      *> alphanumeric item (§1985:VI.6.3.1.1.2 admits only an integer);
      *> fails if the literal is not taken as an integer or is compared
      *> algebraically.
      *> Q-1..Q-4: "12.5" and "12" are nonnumeric: moved to an
      *> alphanumeric item they keep the period as a character, and a
      *> numeric item compares to "12" character by character (fails if
      *> the quoted digits are treated as a numeric literal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0102.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-E1               PIC 9.99.
       01  WS-E2               PIC 99.99.
       01  WS-E3               PIC 999.99.
       01  WS-A2               PIC XX    VALUE "12".
       01  WS-X6               PIC X(6).
       01  WS-N4               PIC 9(4)  VALUE 12.
       01  WS-CNT              PIC 99    VALUE 0.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE .5 TO WS-E1.
           DISPLAY "PT-1 " WS-E1.
           MOVE 12.5 TO WS-E2.
           DISPLAY "PT-2 " WS-E2.
           MOVE 123 TO WS-E3.
           DISPLAY "PT-3 " WS-E3.
      * INT-1: 12 treated as moved to a 2-character alphanumeric item.
           IF WS-A2 = 12
               DISPLAY "INT-1 EQ"
           ELSE
               DISPLAY "INT-1 NE".
           MOVE "12.5" TO WS-X6.
           DISPLAY "Q-1 [" WS-X6 "]".
           INSPECT WS-X6 TALLYING WS-CNT FOR ALL ".".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "Q-2 " WS-CNT-E.
      * Q-3: "0012" against "12  ": '0' differs from '1', NOT EQUAL.
           IF WS-N4 = "12"
               DISPLAY "Q-3 EQ"
           ELSE
               DISPLAY "Q-3 NE".
      * Q-4: the same digits unquoted compare algebraically, EQUAL.
           IF WS-N4 = 12
               DISPLAY "Q-4 EQ"
           ELSE
               DISPLAY "Q-4 NE".
           EXIT PROGRAM.
       END PROGRAM G85BF0102.
      *>--- test
      *> id: pb5924-numeric-literal-18-digits-85
      *> rules: [1985-SR-IV.4.2.2.2.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.2.2 (cite.py: OK): "numeric literals of 1 through 18 digits in length"
      *> Numeric literals of 18 digits (integer, fraction, signed) keep
      *> every digit in MOVE, COMPUTE and a comparison.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUML18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N18               PIC 9(18).
       01  D18               PIC V9(18).
       01  D18-X REDEFINES D18 PIC X(18).
       01  S18               PIC S9(18) SIGN LEADING SEPARATE.
       01  N18-E PIC ZZZZZZZZZZZZZZZZZ9.
       01  S18-E PIC +999999999999999999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123456789012345678 TO N18.
           MOVE N18 TO N18-E
           DISPLAY N18-E.
           MOVE .123456789012345678 TO D18.
           DISPLAY D18-X.
           MOVE -987654321098765432 TO S18.
           MOVE S18 TO S18-E
           DISPLAY S18-E.
           COMPUTE N18 = 999999999999999999 - 1.
           MOVE N18 TO N18-E
           DISPLAY N18-E.
           IF N18 < 999999999999999999
               DISPLAY "LT".
           MOVE 7 TO N18.
           MOVE N18 TO N18-E
           DISPLAY N18-E.
           EXIT PROGRAM.
       END PROGRAM NUML18.
