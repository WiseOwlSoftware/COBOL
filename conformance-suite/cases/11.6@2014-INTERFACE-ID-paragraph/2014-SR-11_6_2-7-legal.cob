      *>--- conformance-case
      *> id: 2014-SR-11_6_2-7-legal
      *> rules: [2014-SR-11.6.2-7]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR7 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1627 USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END INTERFACE I1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1627M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1627M.
