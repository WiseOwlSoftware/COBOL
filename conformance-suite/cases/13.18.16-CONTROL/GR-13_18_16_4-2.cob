      *>--- conformance-case
      *> id: GR-13_18_16_4-2
      *> rules: [GR-13.18.16.4-2, DOC-A.4.11-8, DOC-A.4.11-24,
      *>    GR-13.8.6.3-p1, GR-13.8.6.1-p1, 2014-GR-13.18.16.3-2,
      *>    2014-FMT-13.18.16.1, 2014-GR-13.18.16.3-5, GR-13.18.16.4-5,
      *>    2014-GR-13.8.5.2-p1, 2014-DOC-A.4.10-8]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.4 GR2 (CONTROL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLFIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CTLFIN.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-DEPT PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-DEPT.
       01  CH-FIN TYPE CONTROL HEADING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "CHFIN".
       01  CH-DEP TYPE CONTROL HEADING WS-DEPT LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "CHDEP".
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE WS-DEPT.
       01  CF-DEP TYPE CONTROL FOOTING WS-DEPT LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "CFDEP".
       01  CF-FIN TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "CFFIN".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING CH-FIN.
       D1-P.
           DISPLAY "CH FINAL".
       D2 SECTION.
           USE BEFORE REPORTING CH-DEP.
       D2-P.
           DISPLAY "CH DEPT".
       D3 SECTION.
           USE BEFORE REPORTING DET.
       D3-P.
           DISPLAY "DETAIL".
       D4 SECTION.
           USE BEFORE REPORTING CF-DEP.
       D4-P.
           DISPLAY "CF DEPT".
       D5 SECTION.
           USE BEFORE REPORTING CF-FIN.
       D5-P.
           DISPLAY "CF FINAL".
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-DEPT
           GENERATE DET
           GENERATE DET
           MOVE 2 TO WS-DEPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
