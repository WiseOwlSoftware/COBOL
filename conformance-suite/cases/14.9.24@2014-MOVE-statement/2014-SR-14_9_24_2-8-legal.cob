      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-8-legal
      *> rules: [2014-SR-14.9.24.2-8]
      *> accept: [2014]
      *> requires: [2014-A.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR8 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE BINARY-SHORT VALUE 5.
       01 D USAGE BINARY-DOUBLE VALUE 6.
       01 N PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S TO N.
           DISPLAY "[" N "]".
           MOVE D TO N.
           DISPLAY "[" N "]".
           STOP RUN.
