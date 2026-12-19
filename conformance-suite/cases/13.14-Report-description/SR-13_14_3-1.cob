      *>--- conformance-case
      *> id: SR-13_14_3-1
      *> rules: [SR-13.14.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.14.3 SR1 (Report description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTONE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTONE.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SALES-RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       01  WS-PG  PIC 9.
       01  WS-N   PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       01  WS-PG-E PIC X.
       REPORT SECTION.
       RD  SALES-RPT
           PAGE LIMIT IS 60 LINES.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC ZZ9 SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SALES-RPT
           PERFORM 3 TIMES
               ADD 10 TO WS-AMT
               GENERATE DET-LINE
               ADD 1 TO WS-N
           END-PERFORM
           MOVE PAGE-COUNTER OF SALES-RPT TO WS-PG
           TERMINATE SALES-RPT
           CLOSE RPT-FILE
           MOVE WS-N TO WS-N-E
           DISPLAY "GENERATED " WS-N-E
           MOVE WS-PG TO WS-PG-E
           DISPLAY "PAGE " WS-PG-E
           STOP RUN.
