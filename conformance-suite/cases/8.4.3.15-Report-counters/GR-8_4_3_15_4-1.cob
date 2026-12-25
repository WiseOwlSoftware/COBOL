      *>--- conformance-case
      *> id: GR-8_4_3_15_4-1
      *> rules: [GR-8.4.3.15.4-1, 2014-GR-8.4.2.15.3-1,
      *>    2002-GR-8.4.2.14.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.15.4 GR1 (Report counters). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.15.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-SG PIC -9(3).
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 50.
       01  DTL TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           MOVE -7 TO PAGE-COUNTER
           MOVE PAGE-COUNTER TO WS-SG
           DISPLAY WS-SG
           MOVE 3.9 TO PAGE-COUNTER
           MOVE PAGE-COUNTER TO WS-SG
           DISPLAY WS-SG
           TERMINATE RPT1
           CLOSE RPT-FILE
           STOP RUN.
