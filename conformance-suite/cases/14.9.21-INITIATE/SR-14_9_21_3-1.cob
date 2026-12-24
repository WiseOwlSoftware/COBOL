      *>--- conformance-case
      *> id: SR-14_9_21_3-1
      *> rules: [SR-14.9.21.3-1, 2014-SR-14.9.20.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.3 SR1 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.21.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 60 LINES.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           DISPLAY "INITIATED"
           TERMINATE RPT1
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
