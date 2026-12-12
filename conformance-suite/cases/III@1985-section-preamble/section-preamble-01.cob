      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-L2_2
      *> rules: [1985-GR-III.2-L2.2]
      *> portable: unverified
      *>---
      *> §1985:III.2 GRL2.2 ((section preamble)). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1646 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 (2) Integer: a numeric data item with no digit
      * positions right of the decimal point. PERFORM identifier-1
      * TIMES requires an integer item; N PIC 9V9 is not one.
      * Control: L22_integer_item_control.cob (N PIC 99).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L22R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 2.0.
       01  C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM ADD-ONE N TIMES.
           DISPLAY "L22R ACCEPTED " C.
           STOP RUN.
       ADD-ONE.
           ADD 1 TO C.
      *>--- test
      *> id: 1985-GR-III_2-L4_1
      *> rules: [1985-GR-III.2-L4.1]
      *> accept: [85]
      *>---
      *> §1985:III.2 GRL4.1 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPAREN.
      * 1985 III.2 Text Word (1): parentheses are text words
      * REGARDLESS OF CONTEXT, so inside PICTURE X(6) the 6 is a
      * text word that ==6== BY ==3== replaces: W-A is PIC X(3).
       REPLACE ==6== BY ==3==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A          PIC X(6) VALUE "ABC".
       01  W-B          PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           MOVE "PQRSTU" TO W-A.
           DISPLAY "[" W-A "]".
           IF W-A = "PQR" DISPLAY "PICPAREN PASS"
               ELSE DISPLAY "PICPAREN FAIL".
           EXIT PROGRAM.
       END PROGRAM PICPAREN.
      *>--- test
      *> id: 1985-GR-III_2-L4_3
      *> rules: [1985-GR-III.2-L4.3, 1985-GR-III.2-p316]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs a numeric item
      *> as it is, and "Any conversion of data required between
      *> literal-1 or the data item referenced by identifier-1 and the
      *> hardware device is defined by the implementor"
      *> (§1985:VI.6.10.4 GR1), so the form of the digits is the
      *> implementor's. The test puts program text past column 72, and
      *> "Area B occupies a finite number of character positions
      *> specified by the implementor" (§1985:C.2 item 7), so where
      *> margin R lies is the implementor's. No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:III.2 GRL4.3; §1985:III.2 p316 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TEXTWRD2.
000300* 1985 III.2 Text Word: words lie between margin A and margin R
000400* (sequence area and columns 73-80 are not text words) and a
000500* comment line is not a text word, so a two-word match spans
000600* both.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  W-A          PIC 9 VALUE 0.
001000 01  W-B          PIC 9 VALUE 0.
001100 PROCEDURE DIVISION.
001200 P1.
001300     REPLACE ==MOVE 1== BY ==MOVE 2==.
001400     MOVE                                                         IDENTXXX
001500*    A COMMENT LINE BETWEEN THE TWO WORDS
001600     1 TO W-A.
001700     MOVE 1 TO W-B.
001800     REPLACE OFF.
001900     DISPLAY "A=" W-A " B=" W-B.
002000     IF W-A = 2 AND W-B = 2 DISPLAY "TEXTWRD2 PASS"
002100         ELSE DISPLAY "TEXTWRD2 FAIL".
002200     EXIT PROGRAM.
       END PROGRAM TEXTWRD2.
      *>--- test
      *> id: 1985-GR-III_2-T7_1
      *> rules: [1985-GR-III.2-T7.1, 1985-GR-III.2-T7.2, 1985-GR-III.2-T7.3, 1985-GR-III.2-T7.4, 1985-GR-III.2-T7.5, 1985-GR-III.2-p249, 1985-GR-III.2-p270, 1985-GR-III.2-p296]
      *> accept: [85]
      *>---
      *> §1985:III.2 Table 7 row 1; §1985:III.2 Table 7 row 2;
      *> §1985:III.2 Table 7 row 3; §1985:III.2 Table 7 row 4;
      *> §1985:III.2 Table 7 row 5; §1985:III.2 p249; §1985:III.2 p270;
      *> §1985:III.2 p296 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPECCHAR.
      * 1985 III.2 Special Character set: + - * / = as operators,
      * PICTURE symbols and relation character; resultant identifiers.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A          PIC S9(4) VALUE 7.
       01  B          PIC S9(4) VALUE 3.
       01  R1         PIC S9(4).
       01  R2         PIC S9(4).
       01  E1         PIC +9999.
       01  E2         PIC -9999.
       01  E3         PIC ***99.
       01  E4         PIC 99/99/99.
       01  R1-E PIC +9999.
       01  R2-E PIC +9999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R1 = A + B * 2 - 8 / 4.
           MOVE R1 TO R1-E
           DISPLAY "R1=" R1-E.
           ADD A TO B GIVING R2.
           MOVE R2 TO R2-E
           DISPLAY "R2=" R2-E.
           MOVE R1 TO E1.
           DISPLAY "E1=" E1.
           MOVE -12 TO E2.
           DISPLAY "E2=" E2.
           MOVE 5 TO E3.
           DISPLAY "E3=" E3.
           MOVE 311285 TO E4.
           DISPLAY "E4=" E4.
           IF R1 = 11 DISPLAY "EQ-OK" ELSE DISPLAY "EQ-BAD".
           IF A > B DISPLAY "GT-OK" ELSE DISPLAY "GT-BAD".
           IF B < A DISPLAY "LT-OK" ELSE DISPLAY "LT-BAD".
           IF A NOT < B DISPLAY "NLT-OK" ELSE DISPLAY "NLT-BAD".
           IF A IS GREATER THAN B AND B IS LESS THAN A
               AND R1 IS EQUAL TO 11 DISPLAY "WORDS-OK"
           ELSE DISPLAY "WORDS-BAD".
           EXIT PROGRAM.
       END PROGRAM SPECCHAR.
