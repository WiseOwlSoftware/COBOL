      *>--- conformance-case
      *> id: 2014-GR-11_6_3-4-legal
      *> rules: [2014-GR-11.6.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.3 GR4 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1634 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION USING X.
       END METHOD PUT-IT.
       END INTERFACE I1634.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1634M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM GR1634M.
