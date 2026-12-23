      *>--- conformance-case
      *> id: 2014-SR-14_9_25_2-4-legal
      *> rules: [2014-SR-14.9.25.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.25.2 SR4 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE .5.
       01 B PIC 9(19) VALUE 2.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B.
           MOVE B TO E.
           DISPLAY "[" E "]".
           STOP RUN.
