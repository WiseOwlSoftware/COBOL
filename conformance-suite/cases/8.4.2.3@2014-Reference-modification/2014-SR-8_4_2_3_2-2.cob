      *>--- conformance-case
      *> id: 2014-SR-8_4_2_3_2-2
      *> rules: [2014-SR-8.4.2.3.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.3.2 SR2 (Reference-modification). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (10, 8) (5:4) TO B
           DISPLAY B
           STOP RUN.
