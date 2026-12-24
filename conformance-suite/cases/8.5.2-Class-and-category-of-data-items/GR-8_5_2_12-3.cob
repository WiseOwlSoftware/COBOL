      *>--- conformance-case
      *> id: GR-8_5_2_12-3
      *> rules: [GR-8.5.2.12-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "LCOUT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W PIC 99.
       01  W-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           INITIATE RPT
           COMPUTE W = LINE-COUNTER + 7
           MOVE W TO W-E
           DISPLAY W-E
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
