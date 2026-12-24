      *>--- conformance-case
      *> id: GR-14_9_45_4-3
      *> rules: [GR-14.9.45.4-3, DOC-A.4.11-23]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.45.4 GR3 (SUPPRESS statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUPPRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-SUP   PIC X VALUE "N".
       01  WS-LC1   PIC 9(4) VALUE 0.
       01  WS-LC2   PIC 9(4) VALUE 0.
       01  WS-LC3   PIC 9(4) VALUE 0.
       01  WS-VAL   PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 60 LINES.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE WS-VAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DL-USE SECTION.
           USE BEFORE REPORTING DL.
       DL-USE-P.
           IF WS-SUP = "Y"
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-VAL
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC1
           MOVE "Y" TO WS-SUP
           MOVE 2 TO WS-VAL
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC2
           IF WS-LC2 = WS-LC1
               DISPLAY "SUPPRESSED UNCHANGED"
           ELSE
               DISPLAY "SUPPRESSED CHANGED"
           END-IF
           MOVE "N" TO WS-SUP
           MOVE 3 TO WS-VAL
           GENERATE DL
           MOVE LINE-COUNTER TO WS-LC3
           IF WS-LC3 = WS-LC2 + 1
               DISPLAY "PRINTED ADVANCED 1"
           ELSE
               DISPLAY "PRINTED WRONG"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
