      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-1
      *> rules: [1985-GR-VI.6.3.1.2-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.2 GR1 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(3) VALUE "123".
       01  A2 PIC X(3) VALUE "12A".
       01  N1 PIC S9(3) VALUE -123.
       PROCEDURE DIVISION.
       P1.
           IF A1 IS NUMERIC
               DISPLAY "A1 NUMERIC"
           ELSE
               DISPLAY "A1 NOT NUMERIC".
           IF A2 IS NUMERIC
               DISPLAY "A2 NUMERIC"
           ELSE
               DISPLAY "A2 NOT NUMERIC".
           IF N1 IS NUMERIC
               DISPLAY "N1 NUMERIC"
           ELSE
               DISPLAY "N1 NOT NUMERIC".
           EXIT PROGRAM.
       END PROGRAM NUMTST.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-2
      *> rules: [1985-GR-VI.6.3.1.2-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.2 GR2 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-MIXED  PIC X(10) VALUE "Ab Cd eF".
       01  W-DIGIT  PIC X(10) VALUE "Ab1".
       PROCEDURE DIVISION.
       P1.
           IF W-MIXED IS ALPHABETIC
               DISPLAY "MIXED ALPHABETIC"
           ELSE
               DISPLAY "MIXED NOT ALPHABETIC".
           IF W-DIGIT IS ALPHABETIC
               DISPLAY "DIGIT ALPHABETIC"
           ELSE
               DISPLAY "DIGIT NOT ALPHABETIC".
           EXIT PROGRAM.
       END PROGRAM ALPHTST.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-3
      *> rules: [1985-GR-VI.6.3.1.2-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.2 GR3 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPLOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "abc de".
       01 WS-B PIC X(6) VALUE "abCde ".
       PROCEDURE DIVISION.
       P1.
           IF WS-A IS ALPHABETIC-LOWER
               DISPLAY "A LOWER"
           ELSE
               DISPLAY "A NOT LOWER".
           IF WS-B IS ALPHABETIC-LOWER
               DISPLAY "B LOWER"
           ELSE
               DISPLAY "B NOT LOWER".
           EXIT PROGRAM.
       END PROGRAM ALPLOW.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-4
      *> rules: [1985-GR-VI.6.3.1.2-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.2 GR4 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(5) VALUE "AB CD".
       01  W2 PIC X(5) VALUE "AbCD ".
       01  W3 PIC X(5) VALUE "AB1CD".
       PROCEDURE DIVISION.
       P1.
           IF W1 IS ALPHABETIC-UPPER
               DISPLAY "W1 UPPER"
           ELSE
               DISPLAY "W1 NOT UPPER".
           IF W2 IS ALPHABETIC-UPPER
               DISPLAY "W2 UPPER"
           ELSE
               DISPLAY "W2 NOT UPPER".
           IF W3 IS ALPHABETIC-UPPER
               DISPLAY "W3 UPPER"
           ELSE
               DISPLAY "W3 NOT UPPER".
           EXIT PROGRAM.
       END PROGRAM AUTEST.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-5
      *> rules: [1985-GR-VI.6.3.1.2-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5122 - §1985:VI.6.3.1.2 GR5 (class-name-1) and GR2 (ALPHABETIC) over a numeric
      *> edited item. 1985 bars only an item described as numeric: "The ALPHABETIC test cannot be
      *> used with an item whose data description describes the item as numeric"; a numeric edited
      *> item is of the alphanumeric class (§1985:IV.4.3.3), so NE (PIC ZZZ) is tested by content:
      *> zero edits to three spaces (alphabetic, 21 T), 7 to "  7" (not alphabetic, 22 F; not
      *> all vowels, 23 T). The other lines are the slice-04 draft's (kb/Work PB4995), each derived
      *> from GR1 to GR5 and the zero-length group paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122CN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5).
       01  SS PIC S99 SIGN IS LEADING SEPARATE CHARACTER.
       01  SS-X REDEFINES SS PIC XXX.
       01  US PIC 99.
       01  US-X REDEFINES US PIC XX.
       01  NE PIC ZZZ.
       01  CNT PIC 9 VALUE 0.
       01  ZG.
           05  ZT PIC X OCCURS 0 TO 5 TIMES DEPENDING ON CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12345" TO X5.
           IF X5 IS NUMERIC DISPLAY "01 T" ELSE DISPLAY "01 F".
           MOVE "12 45" TO X5.
           IF X5 IS NUMERIC DISPLAY "02 T" ELSE DISPLAY "02 F".
           MOVE "+1234" TO X5.
           IF X5 IS NUMERIC DISPLAY "03 T" ELSE DISPLAY "03 F".
           IF X5 IS NOT NUMERIC DISPLAY "04 T" ELSE DISPLAY "04 F".
           MOVE "+12" TO SS-X.
           IF SS IS NUMERIC DISPLAY "05 T" ELSE DISPLAY "05 F".
           MOVE "-12" TO SS-X.
           IF SS IS NUMERIC DISPLAY "06 T" ELSE DISPLAY "06 F".
           MOVE " 12" TO SS-X.
           IF SS IS NUMERIC DISPLAY "07 T" ELSE DISPLAY "07 F".
           MOVE "012" TO SS-X.
           IF SS IS NUMERIC DISPLAY "08 T" ELSE DISPLAY "08 F".
           MOVE "12" TO US-X.
           IF US IS NUMERIC DISPLAY "09 T" ELSE DISPLAY "09 F".
           MOVE "+2" TO US-X.
           IF US IS NUMERIC DISPLAY "10 T" ELSE DISPLAY "10 F".
           MOVE "Ab Cd" TO X5.
           IF X5 IS ALPHABETIC DISPLAY "11 T" ELSE DISPLAY "11 F".
           IF X5 IS ALPHABETIC-LOWER DISPLAY "12 T"
               ELSE DISPLAY "12 F".
           IF X5 IS ALPHABETIC-UPPER DISPLAY "13 T"
               ELSE DISPLAY "13 F".
           MOVE "ab cd" TO X5.
           IF X5 IS ALPHABETIC-LOWER DISPLAY "14 T"
               ELSE DISPLAY "14 F".
           MOVE "AB CD" TO X5.
           IF X5 IS ALPHABETIC-UPPER DISPLAY "15 T"
               ELSE DISPLAY "15 F".
           MOVE "AB1CD" TO X5.
           IF X5 IS ALPHABETIC DISPLAY "16 T" ELSE DISPLAY "16 F".
           IF X5 IS NOT ALPHABETIC DISPLAY "17 T" ELSE DISPLAY "17 F".
           MOVE "AEIOU" TO X5.
           IF X5 IS VOWEL DISPLAY "18 T" ELSE DISPLAY "18 F".
           MOVE "AE OU" TO X5.
           IF X5 IS VOWEL DISPLAY "19 T" ELSE DISPLAY "19 F".
           IF X5 IS NOT VOWEL DISPLAY "20 T" ELSE DISPLAY "20 F".
           MOVE ZERO TO NE.
           IF NE IS ALPHABETIC DISPLAY "21 T" ELSE DISPLAY "21 F".
           MOVE 7 TO NE.
           IF NE IS ALPHABETIC DISPLAY "22 T" ELSE DISPLAY "22 F".
           IF NE IS NOT VOWEL DISPLAY "23 T" ELSE DISPLAY "23 F".
           MOVE 0 TO CNT.
           IF ZG IS ALPHABETIC DISPLAY "24 T" ELSE DISPLAY "24 F".
           IF ZG IS NOT ALPHABETIC DISPLAY "25 T" ELSE DISPLAY "25 F".
           IF ZG IS NUMERIC DISPLAY "26 T" ELSE DISPLAY "26 F".
           IF ZG IS NOT NUMERIC DISPLAY "27 T" ELSE DISPLAY "27 F".
           IF ZG IS VOWEL DISPLAY "28 T" ELSE DISPLAY "28 F".
           EXIT PROGRAM.
       END PROGRAM PB5122CN.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-p1
      *> rules: [1985-GR-VI.6.3.1.2-p1, 1985-GR-VI.6.3.1.2-p4, 1985-GR-VI.6.3.1.2-p5, 1985-SR-VI.6.3.1.2-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable. Leg C6 copied the character bytes of the
      *> signed item S3 (-123) into the unsigned U3 through two alphanumeric
      *> REDEFINES and tested U3 NUMERIC. What those bytes hold for the
      *> sign is the implementor's: "the implementor defines what
      *> constitutes valid sign(s) for data items not described with the
      *> SIGN IS SEPARATE clause" (§1985:VI.6.3.1.2 p5), so no portable
      *> program observes C6 and the leg, with S3X and U3X, is removed. C5
      *> stays: S3 is written only by the MOVE and tested NUMERIC, whose
      *> result is T for a valid sign the MOVE put there. Legs H2 and H3
      *> (review R1-4) tested "09AG" against HEXD, whose THRU phrases
      *> name "the contiguous characters in the native character set"
      *> (§1985:VI.4.5.4 GR10): whether G lies inside 0-9 or A-F is the
      *> native set's, "The implementor-defined character set"
      *> (§1985:III.2 p179). They now test HEXL, whose literal lists its
      *> characters ("each character in the literal is included in the
      *> set of characters identified by class-name-1", GR10), so G is
      *> outside it under every native set. H1 reads only HEXD's ends.
      *> §1985:VI.6.3.1.2 p1; §1985:VI.6.3.1.2 p4; §1985:VI.6.3.1.2 p5;
      *> §1985:VI.6.3.1.2 p3 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10CLS.
      * 1985 VI.6.3.1.2: class condition results, NOT, signs,
      * zero-length group item.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F"
           CLASS HEXL IS "0123456789ABCDEF".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X4       PIC X(4).
       01  U3       PIC 9(3).
       01  S3       PIC S9(3).
       01  SS       PIC S9(3) SIGN LEADING SEPARATE.
       01  SSX REDEFINES SS PIC X(4).
       01  ST       PIC S9(3) SIGN TRAILING SEPARATE.
       01  STX REDEFINES ST PIC X(4).
       01  AL       PIC A(4).
       01  N        PIC 9 VALUE 0.
       01  ZG.
           05  ZE   PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P0.
           MOVE "1234" TO X4.
           IF X4 IS NUMERIC DISPLAY "C1 T" ELSE DISPLAY "C1 F".
           MOVE "12A4" TO X4.
           IF X4 IS NUMERIC DISPLAY "C2 T" ELSE DISPLAY "C2 F".
           IF X4 IS NOT NUMERIC DISPLAY "C3 T" ELSE DISPLAY "C3 F".
           MOVE 123 TO U3.
           IF U3 IS NUMERIC DISPLAY "C4 T" ELSE DISPLAY "C4 F".
           MOVE -123 TO S3.
           IF S3 IS NUMERIC DISPLAY "C5 T" ELSE DISPLAY "C5 F".
           MOVE "+123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C7 T" ELSE DISPLAY "C7 F".
           MOVE "-123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C8 T" ELSE DISPLAY "C8 F".
           MOVE " 123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C9 T" ELSE DISPLAY "C9 F".
           MOVE "123*" TO STX.
           IF ST IS NUMERIC DISPLAY "CA T" ELSE DISPLAY "CA F".
           MOVE "123-" TO STX.
           IF ST IS NUMERIC DISPLAY "CB T" ELSE DISPLAY "CB F".
           MOVE "Ab z" TO AL.
           IF AL IS ALPHABETIC DISPLAY "A1 T" ELSE DISPLAY "A1 F".
           MOVE "Ab1z" TO X4.
           IF X4 IS ALPHABETIC DISPLAY "A2 T" ELSE DISPLAY "A2 F".
           MOVE "ab z" TO X4.
           IF X4 IS ALPHABETIC-LOWER DISPLAY "L1 T"
               ELSE DISPLAY "L1 F".
           MOVE "aB z" TO X4.
           IF X4 IS ALPHABETIC-LOWER DISPLAY "L2 T"
               ELSE DISPLAY "L2 F".
           MOVE "AB Z" TO X4.
           IF X4 IS ALPHABETIC-UPPER DISPLAY "U1 T"
               ELSE DISPLAY "U1 F".
           MOVE "AbZ " TO X4.
           IF X4 IS ALPHABETIC-UPPER DISPLAY "U2 T"
               ELSE DISPLAY "U2 F".
           IF X4 IS NOT ALPHABETIC-UPPER DISPLAY "U3 T"
               ELSE DISPLAY "U3 F".
           MOVE "09AF" TO X4.
           IF X4 IS HEXD DISPLAY "H1 T" ELSE DISPLAY "H1 F".
           MOVE "09AG" TO X4.
           IF X4 IS HEXL DISPLAY "H2 T" ELSE DISPLAY "H2 F".
           IF X4 IS NOT HEXL DISPLAY "H3 T" ELSE DISPLAY "H3 F".
           MOVE 0 TO N.
           IF ZG IS NUMERIC DISPLAY "Z1 T" ELSE DISPLAY "Z1 F".
           IF ZG IS ALPHABETIC DISPLAY "Z2 T" ELSE DISPLAY "Z2 F".
           IF ZG IS NOT NUMERIC DISPLAY "Z3 T" ELSE DISPLAY "Z3 F".
           IF ZG IS NOT ALPHABETIC DISPLAY "Z4 T" ELSE DISPLAY "Z4 F".
           IF ZG IS HEXD DISPLAY "Z5 T" ELSE DISPLAY "Z5 F".
           IF ZG IS NOT HEXD DISPLAY "Z6 T" ELSE DISPLAY "Z6 F".
           EXIT PROGRAM.
       END PROGRAM S10CLS.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-p6
      *> rules: [1985-GR-VI.6.3.1.2-p6]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.2 p6 (Simple Conditions). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6916 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Y.
      * VI.6.3.1.2 p6: ALPHABETIC test not on a numeric item
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3       PIC 9(3) VALUE 123.
       01  X3       PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P0.
           IF U3 IS ALPHABETIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-p7
      *> rules: [1985-GR-VI.6.3.1.2-p7]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.2 p7 (Simple Conditions). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6916 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Y.
      * VI.6.3.1.2 p7: ALPHABETIC-LOWER not on numeric
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3       PIC 9(3) VALUE 123.
       01  X3       PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P0.
           IF U3 IS ALPHABETIC-LOWER DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_2-p8
      *> rules: [1985-GR-VI.6.3.1.2-p8]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.2 p8 (Simple Conditions). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6916 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Y.
      * VI.6.3.1.2 p8: ALPHABETIC-UPPER not on numeric
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3       PIC 9(3) VALUE 123.
       01  X3       PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P0.
           IF U3 IS ALPHABETIC-UPPER DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_3-p1
      *> rules: [1985-GR-VI.6.3.1.3-p1, 1985-GR-VI.6.3.1.3-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.3 p1; §1985:VI.6.3.1.3 p2 (Simple Conditions).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10CN.
      * 1985 VI.6.3.1.3: condition-name condition; ranges include
      * end values; comparison follows the relation-condition rules.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V        PIC 99.
           88  LOWR VALUE 10 THRU 20.
           88  ODDS VALUE 1 3 5 7 9.
           88  MIXD VALUE 30 THRU 39 50 60 THRU 61.
       01  W        PIC X(4).
           88  ABC  VALUE "AB".
       01  S        PIC S99.
           88  SZ   VALUE ZERO.
           88  NEG  VALUE -9 THRU -1.
       PROCEDURE DIVISION.
       P0.
           MOVE 10 TO V. IF LOWR DISPLAY "R1 T" ELSE DISPLAY "R1 F".
           MOVE 20 TO V. IF LOWR DISPLAY "R2 T" ELSE DISPLAY "R2 F".
           MOVE 21 TO V. IF LOWR DISPLAY "R3 T" ELSE DISPLAY "R3 F".
           MOVE 09 TO V. IF LOWR DISPLAY "R4 T" ELSE DISPLAY "R4 F".
           MOVE 07 TO V. IF ODDS DISPLAY "V1 T" ELSE DISPLAY "V1 F".
           MOVE 08 TO V. IF ODDS DISPLAY "V2 T" ELSE DISPLAY "V2 F".
           MOVE 50 TO V. IF MIXD DISPLAY "M1 T" ELSE DISPLAY "M1 F".
           MOVE 61 TO V. IF MIXD DISPLAY "M2 T" ELSE DISPLAY "M2 F".
           MOVE 40 TO V. IF MIXD DISPLAY "M3 T" ELSE DISPLAY "M3 F".
           MOVE "AB" TO W. IF ABC DISPLAY "W1 T" ELSE DISPLAY "W1 F".
           MOVE "ABC" TO W. IF ABC DISPLAY "W2 T" ELSE DISPLAY "W2 F".
           MOVE -0 TO S. IF SZ DISPLAY "Z1 T" ELSE DISPLAY "Z1 F".
           MOVE -5 TO S. IF NEG DISPLAY "Z2 T" ELSE DISPLAY "Z2 F".
           MOVE -1 TO S. IF NEG DISPLAY "Z3 T" ELSE DISPLAY "Z3 F".
           MOVE 1 TO S. IF NEG DISPLAY "Z4 T" ELSE DISPLAY "Z4 F".
           IF NOT NEG DISPLAY "Z5 T" ELSE DISPLAY "Z5 F".
           EXIT PROGRAM.
       END PROGRAM S10CN.
      *>--- test
      *> id: 1985-GR-VI_6_3_1_5-p1
      *> rules: [1985-GR-VI.6.3.1.5-p1, 1985-GR-VI.6.3.1.5-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.1.5 p1; §1985:VI.6.3.1.5 p2 (Simple Conditions).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10SG.
      * 1985 VI.6.3.1.5: sign condition on identifiers and arithmetic
      * expressions, with and without NOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P        PIC S9(3)V9 VALUE 0.1.
       01  M        PIC S9(3) COMP VALUE -4.
       01  Z        PIC S9(3) VALUE -0.
       01  U        PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       P0.
           IF P IS POSITIVE DISPLAY "S1 T" ELSE DISPLAY "S1 F".
           IF P IS NEGATIVE DISPLAY "S2 T" ELSE DISPLAY "S2 F".
           IF M IS NEGATIVE DISPLAY "S3 T" ELSE DISPLAY "S3 F".
           IF Z IS ZERO DISPLAY "S4 T" ELSE DISPLAY "S4 F".
           IF Z IS POSITIVE DISPLAY "S5 T" ELSE DISPLAY "S5 F".
           IF Z IS NEGATIVE DISPLAY "S6 T" ELSE DISPLAY "S6 F".
           IF M IS NOT ZERO DISPLAY "S7 T" ELSE DISPLAY "S7 F".
           IF P IS NOT ZERO DISPLAY "S8 T" ELSE DISPLAY "S8 F".
           IF Z IS NOT POSITIVE DISPLAY "S9 T" ELSE DISPLAY "S9 F".
           IF M IS NOT NEGATIVE DISPLAY "SA T" ELSE DISPLAY "SA F".
           IF U IS ZERO DISPLAY "SB T" ELSE DISPLAY "SB F".
           IF M + 4 IS ZERO DISPLAY "E1 T" ELSE DISPLAY "E1 F".
           IF M * 2 + 9 IS POSITIVE DISPLAY "E2 T" ELSE DISPLAY "E2 F".
           IF P - 1 IS NEGATIVE DISPLAY "E3 T" ELSE DISPLAY "E3 F".
           IF (M - P) IS NOT NEGATIVE DISPLAY "E4 T"
               ELSE DISPLAY "E4 F".
           EXIT PROGRAM.
       END PROGRAM S10SG.
      *>--- test
      *> id: pb5924-rel-usage-comp-alnum-85
      *> rules: [1985-SR-VI.6.3.1.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "for all other
      *> comparisons, the operands must have the same usage"
      *> A numeric item of usage COMPUTATIONAL compared with an
      *> alphanumeric item of usage DISPLAY: not two numeric operands,
      *> and their usages differ: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC 99 COMP VALUE 12.
       01  AX PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P0.
           IF NC = AX DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
