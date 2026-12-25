      *>--- conformance-case
      *> id: FMT-13_8_2
      *> rules: [FMT-13.8.2, DOC-A.4.11-1, DOC-A.4.11-3,
      *>    2014-FMT-13.2.1, 2014-FMT-13.8.1, 2014-DOC-A.4.10-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.8.2 (Report section). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RSECOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  RC-TITLE CONSTANT AS "REPORT CONSTANT".
       01  DETAIL-LINE TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY RC-TITLE
           DISPLAY "DONE"
           STOP RUN.
