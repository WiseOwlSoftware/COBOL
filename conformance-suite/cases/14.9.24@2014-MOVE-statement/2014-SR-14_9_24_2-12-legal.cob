      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-12-legal
      *> rules: [2014-SR-14.9.24.2-12]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR12 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(3) VALUE "ABC".
       01 H.
          05 A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G TO H.
           DISPLAY "[" A OF H "]".
           STOP RUN.
