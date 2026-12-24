      *>--- conformance-case
      *> id: 2014-FMT-13_15_1
      *> rules: [2014-FMT-13.15.1]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.15.1 (Report group description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGBACK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGBACK.TXT".
           SELECT IN-FILE ASSIGN TO "RGBACK.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-CH           PIC X.
       WORKING-STORAGE SECTION.
       01  WS-NUM          PIC 9(4) VALUE 0.
       01  WS-TXT          PIC X(2) VALUE "AB".
       01  WS-AMT          PIC 9(3)V99 VALUE 12.50.
       01  WS-EOF          PIC X VALUE "N".
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-POS          PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1  PIC 9(4) DISPLAY SOURCE WS-NUM
                 BLANK ZERO.
           05 COLUMN 6  PIC X(5) JUSTIFIED RIGHT SOURCE WS-TXT.
           05 COLUMN 12 PIC ZZ9.99 SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE 7 TO WS-NUM
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-CH
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
       TAKE-CH.
           EVALUATE IN-CH
               WHEN X"0A"
                   IF WS-LINE NOT = SPACES
                       DISPLAY "[" WS-LINE "]"
                   END-IF
                   MOVE SPACES TO WS-LINE
                   MOVE 0 TO WS-POS
               WHEN X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-POS
                   MOVE IN-CH TO WS-LINE (WS-POS:1)
           END-EVALUATE.
