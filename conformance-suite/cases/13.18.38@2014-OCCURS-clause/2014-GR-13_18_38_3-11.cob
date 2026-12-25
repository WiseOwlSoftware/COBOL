      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-11
      *> rules: [2014-GR-13.18.38.3-11, 2002-GR-13.16.36.3-11,
      *>    GR-13.18.38.4-11]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR11 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PICTURE, VALUE, BLANK WHEN ZERO, SIGN, JUSTIFIED, PRESENT WHEN, GROUP
      *> INDICATE, USAGE and SUM act alike on each repetition.
      *> The last three lines have the VARYING clause: the SOURCE then gives each
      *> repetition a value of its own. Without it one value stands in
      *> both. In line 8 the condition of PRESENT WHEN is false for the
      *> second repetition only, and in line 9 each repetition has a sum
      *> counter with an addend of its own, added once, by GENERATE DET7
      *> (§2014:13.18.54.3 GR7 c). An item of usage national is not shown: how its characters
      *> stand in the columns is the implementor's (§2014:13.18.14.3 GR2).
      *> Fails if a clause acts on the first repetition only, or VARYING
      *> does not change the counter, or the condition or the addend is
      *> evaluated once for all repetitions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rpt.txt".
           SELECT CHK ASSIGN TO "rpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 99 VALUE 0.
       01  WS-L PIC 99 VALUE 1.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-Z PIC 9 VALUE 0.
       01  WS-S PIC S99 VALUE 4.
       01  WS-A PIC X VALUE "A".
       01  WS-F PIC X VALUE "Y".
       01  WS-L-E PIC Z9.
       01  WS-T VALUE "479".
           02  WS-TE PIC 9 OCCURS 3 TIMES.
       REPORT SECTION.
       RD  R PAGE LIMIT 40 LINES.
       01  DET TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 999 OCCURS 2 TIMES STEP 4 VALUE 7.
           02  COLUMN 10 PIC ZZ9 BLANK WHEN ZERO OCCURS 2 TIMES STEP 4
               SOURCE WS-Z.
           02  COLUMN 19 PIC S99 SIGN LEADING SEPARATE OCCURS 2 TIMES
               STEP 4 SOURCE WS-S.
           02  COLUMN 28 PIC X(3) JUSTIFIED RIGHT OCCURS 2 TIMES STEP 4
               SOURCE WS-A.
       01  DET2 TYPE DE LINE PLUS 1.
           02  COLUMN 10 PIC X OCCURS 2 TIMES STEP 2 VALUE "P"
               PRESENT WHEN WS-F = "Y".
           02  COLUMN 20 PIC X VALUE "|".
       01  DET3 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) OCCURS 2 TIMES STEP 4 SOURCE WS-A
               GROUP INDICATE.
           02  COLUMN 10 PIC 999 USAGE DISPLAY OCCURS 2 TIMES STEP 4
               VALUE 5.
       01  DET4 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 OCCURS 2 TIMES STEP 3 SUM WS-S.
       01  DET5 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2 VARYING WS-U
               SOURCE WS-U.
       01  DET6 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2 VARYING WS-V
               SOURCE WS-V PRESENT WHEN WS-V NOT = 2.
       01  DET7 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 VARYING WS-W
               SUM WS-TE (WS-W) UPON DET7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
           GENERATE DET2.
           GENERATE DET3.
           GENERATE DET3.
           MOVE "N" TO WS-F.
           GENERATE DET2.
           GENERATE DET4.
           GENERATE DET5.
           GENERATE DET6.
           GENERATE DET7.
           TERMINATE R.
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
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               MOVE WS-L TO WS-L-E
               DISPLAY WS-L-E " [" WS-LINE (1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
