      *>--- conformance-case
      *> id: FMT-14_9_16_2
      *> rules: [FMT-14.9.16.2, 2014-GR-14.9.15.3-2, GR-14.9.16.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.2 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR7c1) by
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
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       01  WS-TOT PIC 9(4) VALUE 0.
       01  WS-TOT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 2.
           05 TOT-AMT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-AMT
           GENERATE DL
           MOVE 2 TO WS-AMT
           GENERATE DL
           MOVE 3 TO WS-AMT
           GENERATE RPT
           MOVE TOT-AMT TO WS-TOT
           MOVE WS-TOT TO WS-TOT-E
           DISPLAY WS-TOT-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
