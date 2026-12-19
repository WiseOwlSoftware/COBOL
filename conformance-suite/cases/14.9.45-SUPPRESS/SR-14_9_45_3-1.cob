      *>--- conformance-case
      *> id: SR-14_9_45_3-1
      *> rules: [SR-14.9.45.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.45.3 SR1 (SUPPRESS statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUPPR.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-VAL   PIC 9 VALUE 0.
       01  WS-VAL-E PIC X.
       01  WS-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-VAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DET-USE SECTION.
           USE BEFORE REPORTING DET-LINE.
       DET-PARA.
           ADD 1 TO WS-COUNT
           IF WS-VAL = 2
               SUPPRESS PRINTING
               MOVE WS-VAL TO WS-VAL-E
               DISPLAY "SUPPRESSED " WS-VAL-E
           END-IF.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM VARYING WS-VAL FROM 1 BY 1 UNTIL WS-VAL > 3
               GENERATE DET-LINE
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E
           STOP RUN.
