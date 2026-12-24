      *>--- conformance-case
      *> id: SR-13_18_14_3-1
      *> rules: [SR-13.18.14.3-1]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR1 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWCOLS.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWCOLS.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 80 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 80 CHARACTERS.
       01  IN-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X VALUE "N".
       01  WS-FOUND PIC X VALUE "N".
       01  WS-CNT   PIC 9(4) VALUE 0.
       01  WS-POS   PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1  PIC X(3) VALUE "AAA".
           05 COL 5     PIC X(3) VALUE "BBB".
           05 COLUMNS 9 PIC X(3) VALUE "CCC".
           05 COLS 13   PIC X    VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y" OR WS-FOUND = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE 0 TO WS-CNT
                       INSPECT IN-REC TALLYING WS-CNT FOR ALL "AAA"
                       IF WS-CNT > 0
                           MOVE 0 TO WS-POS
                           INSPECT IN-REC TALLYING WS-POS
                               FOR CHARACTERS BEFORE INITIAL "AAA"
                           DISPLAY IN-REC(WS-POS + 1:13)
                           MOVE "Y" TO WS-FOUND
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           IF WS-FOUND = "N"
               DISPLAY "NOT FOUND"
           END-IF
           STOP RUN.
