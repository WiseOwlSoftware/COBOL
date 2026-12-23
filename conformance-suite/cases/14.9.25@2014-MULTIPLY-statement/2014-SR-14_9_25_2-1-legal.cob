      *>--- conformance-case
      *> id: 2014-SR-14_9_25_2-1-legal
      *> rules: [2014-SR-14.9.25.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.25.2 SR1 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 12.
       01 N PIC 9(4) VALUE 2.
       01 R PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY N.
           MOVE N TO R.
           DISPLAY "[" R "]".
           MULTIPLY 2 BY A GIVING R.
           DISPLAY "[" R "]".
           STOP RUN.
