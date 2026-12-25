      *>--- conformance-case
      *> id: 2014-GR-11_9_5_2-1
      *> rules: [2014-GR-11.9.5.2-1, GR-11.9.6.3-1]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.3-9, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:11.9.5.2 GR1 (§2023:11.9.6.3 GR1): "The DEFAULT ROUNDED
      *> clause specifies the type of rounding that applies to any
      *> explicit ROUNDED phrase that does not include an explicit MODE
      *> phrase." The ROUNDED phrases are those of a SOURCE clause and
      *> of a SUM clause in the report section. The mode is TRUNCATION:
      *> 2 / 3 is printed as 0.6 and the sum 0.65 as 0.6.
      *> Fails if the report section rounds by the mode that applies
      *> without the clause, NEAREST-AWAY-FROM-ZERO (0.7 and 0.7).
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
