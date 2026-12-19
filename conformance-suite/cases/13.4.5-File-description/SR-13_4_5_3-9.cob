      *>--- conformance-case
      *> id: SR-13_4_5_3-9
      *> rules: [SR-13.4.5.3-9]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.5.3 SR9 (File description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-N  PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-LINE TYPE DETAIL.
           05 LINE NUMBER PLUS 1.
              10 COLUMN NUMBER 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           DISPLAY "OPEN " WS-FS
           INITIATE RPT-1
           MOVE 1 TO WS-N
           GENERATE DET-LINE
           TERMINATE RPT-1
           CLOSE RPT-FILE
           DISPLAY "CLOSE " WS-FS
           STOP RUN.
