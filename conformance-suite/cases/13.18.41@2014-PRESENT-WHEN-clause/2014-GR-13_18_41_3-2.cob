      *>--- conformance-case
      *> id: 2014-GR-13_18_41_3-2
      *> rules: [2014-GR-13.18.41.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.41.3 GR2 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PWG2OUT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01 ON-SW PIC 9 VALUE 1.
       01 OFF-SW PIC 9 VALUE 0.
       01 ED PIC Z9.
       01 EP PIC Z9.
       REPORT SECTION.
       RD R PAGE LIMIT 20 LINES.
       01 DET TYPE DETAIL.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC X VALUE "A".
          03 PRESENT WHEN OFF-SW = 1.
             05 LINE PLUS 3 PRESENT WHEN ON-SW = 1.
                07 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE R
           GENERATE DET
           PERFORM SHOW-IT
           TERMINATE R
           CLOSE RPT-FILE
           STOP RUN.
       SHOW-IT.
           MOVE LINE-COUNTER TO ED
           MOVE PAGE-COUNTER TO EP
           DISPLAY "LC=" ED " PC=" EP.
