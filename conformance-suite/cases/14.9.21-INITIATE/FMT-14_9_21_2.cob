      *>--- conformance-case
      *> id: FMT-14_9_21_2
      *> rules: [FMT-14.9.21.2, DOC-A.4.11-22, 2014-FMT-13.4.4.1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.2 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.21.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITRW2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "INITRW2.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORTS ARE RPT-A RPT-B.
       REPORT SECTION.
       RD  RPT-A.
       01  DL-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B.
       01  DL-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           GENERATE DL-A
           GENERATE DL-B
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
