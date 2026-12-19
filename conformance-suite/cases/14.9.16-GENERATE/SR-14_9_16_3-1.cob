      *>--- conformance-case
      *> id: SR-14_9_16_3-1
      *> rules: [SR-14.9.16.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.16.3 SR1 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENRPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD  RPT1
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC ZZ9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE IN RPT1
           MOVE 7 TO WS-AMT
           GENERATE DET-LINE OF RPT1
           DISPLAY TOT
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
