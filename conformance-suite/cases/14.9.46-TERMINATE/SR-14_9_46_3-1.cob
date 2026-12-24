      *>--- conformance-case
      *> id: SR-14_9_46_3-1
      *> rules: [SR-14.9.46.3-1, 2014-SR-14.9.42.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.3 SR1 (TERMINATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.46.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMRPT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TERMRPT2.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SIMPLE-RPT.
       REPORT SECTION.
       RD  SIMPLE-RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SIMPLE-RPT
           GENERATE DETAIL-LINE
           TERMINATE SIMPLE-RPT
           DISPLAY "TERMINATED"
           CLOSE RPT-FILE
           STOP RUN.
