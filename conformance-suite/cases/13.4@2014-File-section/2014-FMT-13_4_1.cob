      *>--- conformance-case
      *> id: 2014-FMT-13_4_1
      *> rules: [2014-FMT-13.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.1 (File section). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF034.
       DATA DIVISION.
       FILE SECTION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           STOP RUN.
