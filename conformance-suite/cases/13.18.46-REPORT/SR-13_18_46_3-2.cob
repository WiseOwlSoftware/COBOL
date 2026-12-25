      *>--- conformance-case
      *> id: SR-13_18_46_3-2
      *> rules: [SR-13.18.46.3-2, 2014-FMT-8.4.1.1.1,
      *>    2014-SR-13.18.46.2-2,
      *>    2002-FMT-8.4.2.1.1, 2014-FMT-8.4.2.1.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR2 (REPORT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTONE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R1.TXT".
           SELECT F2 ASSIGN TO "R2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           REPORT IS R1.
       FD  F2
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-P PIC 9.
       01  WS-L PIC 9.
       01  WS-P-E PIC X.
       01  WS-L-E PIC X.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT 10.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "ALPHA".
       RD  R2
           PAGE LIMIT 10.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           INITIATE R1 R2.
           MOVE PAGE-COUNTER IN R1 TO WS-P.
           MOVE LINE-COUNTER IN R1 TO WS-L.
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "R1 " WS-P-E WS-L-E.
           MOVE PAGE-COUNTER IN R2 TO WS-P.
           MOVE LINE-COUNTER IN R2 TO WS-L.
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "R2 " WS-P-E WS-L-E.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1 R2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
