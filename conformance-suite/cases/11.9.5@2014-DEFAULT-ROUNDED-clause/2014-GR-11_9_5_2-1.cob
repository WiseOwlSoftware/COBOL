      *>--- conformance-case
      *> id: 2014-GR-11_9_5_2-1
      *> rules: [2014-GR-11.9.5.2-1]
      *> accept: [2014]
      *> requires: [2014-A.3-4, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.5.2 GR1 (DEFAULT ROUNDED clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DR18RPT.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "dr18rpt.txt".
           SELECT CHK ASSIGN TO "dr18rpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9 VALUE 2.
       01  WS-B    PIC 9V99 VALUE 0.65.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(4) VALUE "SRC".
           03  COLUMN 6 PIC 9.9 SOURCE WS-A / 3 ROUNDED.
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "SUM".
               03  COLUMN 6 PIC 9.9 SUM WS-B ROUNDED.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY WS-LINE(1:8)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
