      *>--- conformance-case
      *> id: GR-13_18_46_4-1
      *> rules: [GR-13.18.46.4-1, DOC-A.4.11-2, DOC-A.4.11-15,
      *>    GR-9.1.22-p1, 2014-GR-13.18.46.3-1, 2014-DOC-A.4.10-15]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.4 GR1 (REPORT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTFILE".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-C1 PIC 9.
       01  WS-C2 PIC 9.
       01  WS-C1-E PIC X.
       01  WS-C2-E PIC X.
       REPORT SECTION.
       RD  R1.
       01  R1-DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  R2.
       01  R2-DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           GENERATE R1-DET
           GENERATE R1-DET
           GENERATE R2-DET
           MOVE LINE-COUNTER OF R1 TO WS-C1
           MOVE LINE-COUNTER OF R2 TO WS-C2
           TERMINATE R1 R2
           CLOSE RPT-FILE
           MOVE WS-C1 TO WS-C1-E
           DISPLAY "R1 LINES " WS-C1-E
           MOVE WS-C2 TO WS-C2-E
           DISPLAY "R2 LINES " WS-C2-E
           STOP RUN.
