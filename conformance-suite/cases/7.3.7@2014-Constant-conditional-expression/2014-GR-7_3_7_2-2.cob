      *>--- conformance-case
      *> id: 2014-GR-7_3_7_2-2
      *> rules: [2014-GR-7.3.7.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.7.2 GR2 (Constant conditional expression). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS SAMECASE.
       SPECIAL-NAMES.
           ALPHABET SAMECASE IS "a" ALSO "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "a".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W = "A" DISPLAY "RUN-EQ" ELSE DISPLAY "RUN-NE".
       >>IF "a" = "A"
           DISPLAY "CCE-EQ".
       >>ELSE
           DISPLAY "CCE-NE".
       >>END-IF
           STOP RUN.
