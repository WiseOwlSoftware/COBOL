      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-11-legal
      *> rules: [2014-SR-13.18.40.2-11]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR11 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3522.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC $(32).
       01  B PIC 9(20)P(11).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" FUNCTION TRIM(A) "]".
           STOP RUN.
