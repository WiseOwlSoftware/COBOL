      *>--- conformance-case
      *> id: SR-8_4_3_15_3-2
      *> rules: [SR-8.4.3.15.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.15.3 SR2 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCNTQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-N            PIC 9(3).
       01  WS-N-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT-A.
       01  DET-A TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B.
       01  DET-B TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           MOVE 5 TO PAGE-COUNTER OF RPT-B
           MOVE PAGE-COUNTER OF RPT-A TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "PAGE A " WS-N-E
           MOVE PAGE-COUNTER OF RPT-B TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "PAGE B " WS-N-E
           MOVE LINE-COUNTER OF RPT-A TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LINE A " WS-N-E
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           STOP RUN.
