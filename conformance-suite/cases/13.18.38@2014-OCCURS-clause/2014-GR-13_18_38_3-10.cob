      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-10
      *> rules: [2014-GR-13.18.38.3-10]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR10 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> b) relative COLUMNs in a group under a LINE entry and d) relative LINEs in
      *> a group, both with no STEP.
      *> Lines 9 and 11 show the other two arms: a) a relative COLUMN and
      *> c) a relative LINE in the entry of the OCCURS clause itself.
      *> Fails if a repetition starts at the place of the one before, or
      *> the relative number is taken once for all of them.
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
       01 WS-N PIC 9 VALUE 2.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT 40 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  OCCURS 3 TIMES.
                   04  COLUMN PLUS 2 PIC X VALUE "A".
                   04  COLUMN PLUS 1 PIC X VALUE "B".
           02  OCCURS 2 TIMES.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "P".
               03  LINE PLUS 2.
                   04  COLUMN 1 PIC X VALUE "Q".
       01  DET-2 TYPE DE.
           02  LINE PLUS 2 OCCURS 2 TIMES.
               03  COLUMN PLUS 2 PIC X OCCURS 2 TIMES VALUE "R".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
           GENERATE DET-2.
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
