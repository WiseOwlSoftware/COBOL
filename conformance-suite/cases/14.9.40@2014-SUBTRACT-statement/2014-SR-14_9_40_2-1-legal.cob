      *>--- conformance-case
      *> id: 2014-SR-14_9_40_2-1-legal
      *> rules: [2014-SR-14.9.40.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.40.2 SR1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(20) VALUE 1.
          05 B PIC V9(12) VALUE .25.
       01 G2.
          05 A PIC 9(20) VALUE 3.
          05 B PIC V9(12) VALUE .75.
       01 A-E PIC Z9.
       01 B-E PIC .99.
       PROCEDURE DIVISION.
      * each pair is within 31 digits, the two pairs together are 32
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E
           MOVE B OF G2 TO B-E
           DISPLAY A-E " " B-E.
           STOP RUN.
