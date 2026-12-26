      *>--- conformance-case
      *> id: 2014-GR-13_18_63_3-20
      *> rules: [GR-13.18.63.4-23, SR-13.18.63.3-35,
      *>    2014-GR-13.18.63.3-20, 2002-GR-13.16.61.3-19,
      *>    2002-SR-13.16.61.2-26, 2014-SR-13.18.63.2-29,
      *>    2002-SR-13.16.61.2-7, 2014-SR-13.18.63.2-7,
      *>    SR-13.18.63.3-17]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.3 GR20 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-13.18.63.3-20: VALUE operands are assigned
      *> horizontally then vertically, cyclically, to suppressed items
      *> too
      *> §2023:13.18.63.4 GR23 and §2023:13.18.63.3 SR35 keep the rules.
      *> Fails if the operands are not given to the items horizontally,
      *> then vertically, begun again when they run out, and counted for
      *> the line that is not printed.
      *> The entry with S and T does not repeat, and is subordinate to
      *> one that does (SR35: "shall be subordinate to a repeating
      *> entry"). The entry with A to L has 3 repetitions in 2 groups
      *> on 2 lines, and 12 operands: the product over two higher
      *> levels. A compiler that multiplies by one level only refuses
      *> them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44GR20.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s44gr20.rpt".
           SELECT CHK ASSIGN TO "s44gr20.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OL.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-OL PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
      *> as many operands as repetitions: assigned in order
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VALUE "A" "B" "C".
      *> horizontally first, then vertically
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VALUE "1" "2" "3" "4" "5" "6".
      *> the same operands again at the next higher level
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VALUE "D" "E" "F".
      *> PRESENT WHEN suppresses the first line; its operands are used
           02  LINE PLUS 1 OCCURS 2 TIMES VARYING K PRESENT WHEN K = 2.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VALUE "M" "N" "O" "P" "Q" "R".
      *> the entry itself does not repeat
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X VALUES "S" "T".
      *> two higher levels
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  OCCURS 2 TIMES STEP 6.
                   04  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                       VALUES "A" "B" "C" "D" "E" "F"
                              "G" "H" "I" "J" "K" "L".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OL.
           GENERATE DET.
           TERMINATE R-OL.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
