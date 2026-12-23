      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-25-2
      *> rules: [2014-SR-13.18.38.2-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR25 (OCCURS clause). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2021 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> d): under a LINE entry, a subordinate absolute COLUMN and no STEP.
      *> Violating line: 03 OCCURS 2 TIMES. Expect COBOL2021.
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
       REPORT SECTION.
       RD  R PAGE LIMIT 40 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES.
                   04  COLUMN 3 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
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
               DISPLAY WS-L " [" WS-LINE (1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
