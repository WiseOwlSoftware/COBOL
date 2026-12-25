      *>--- conformance-case
      *> id: 2014-FMT-13_18_37_1-legal
      *> rules: [2014-FMT-13.18.37.1, 2002-FMT-13.16.35.1,
      *>    FMT-13.18.37.2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.37.1 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.37.1: WITH may be omitted before RESET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS R.
       WORKING-STORAGE SECTION.
       01 EP PIC Z9.
       01 EL PIC Z9.
       REPORT SECTION.
       RD R PAGE LIMIT 20 LINES FIRST DETAIL 2.
       01 D1 TYPE DETAIL NEXT GROUP NEXT PAGE RESET.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "A".
       01 D2 TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           INITIATE R.
           GENERATE D1.
           GENERATE D2.
           MOVE PAGE-COUNTER TO EP. MOVE LINE-COUNTER TO EL.
           DISPLAY "P" EP " L" EL.
           TERMINATE R.
           CLOSE F.
           STOP RUN.
