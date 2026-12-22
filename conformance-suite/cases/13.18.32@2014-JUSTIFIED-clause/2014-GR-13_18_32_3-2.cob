      *>--- conformance-case
      *> id: 2014-GR-13_18_32_3-2
      *> rules: [2014-GR-13.18.32.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.32.3 GR2 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. J2NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NB PIC 1(4) USAGE NATIONAL JUSTIFIED.
       01  BB PIC 1(4) USAGE BIT JUSTIFIED.
       PROCEDURE DIVISION.
           MOVE B"1" TO NB
           MOVE B"1" TO BB
           DISPLAY "[" NB "]"
           DISPLAY "[" BB "]"
           STOP RUN.
