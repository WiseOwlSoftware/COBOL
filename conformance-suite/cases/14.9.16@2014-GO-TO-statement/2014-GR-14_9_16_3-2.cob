      *>--- conformance-case
      *> id: 2014-GR-14_9_16_3-2
      *> rules: [2014-GR-14.9.16.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.16.3 GR2 (GO TO statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR2SU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL PIC S9 VALUE -2.
       01 G.
          05 W-X PIC X(2) VALUE "AB".
       01 R REDEFINES G.
          05 W-N PIC 9(2).
       PROCEDURE DIVISION.
       T1.
           GO TO P1 P2 DEPENDING ON SEL.
           DISPLAY "NEG-FELL".
       T2.
           GO TO P3 P4 DEPENDING ON W-N.
           DISPLAY "NONNUM-FELL".
       T3.
           MOVE 2 TO SEL.
           GO TO P1 P2 DEPENDING ON SEL.
           DISPLAY "BAD".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
       P4.
           DISPLAY "P4".
           STOP RUN.
