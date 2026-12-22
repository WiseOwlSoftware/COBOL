      *>--- conformance-case
      *> id: 2014-SR-11_5_2-1
      *> rules: [2014-SR-11.5.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.5.2 SR1 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1152F AS N"G1152NAT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION G1152F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION K AS "G1152NAT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION K TO V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAINP.
