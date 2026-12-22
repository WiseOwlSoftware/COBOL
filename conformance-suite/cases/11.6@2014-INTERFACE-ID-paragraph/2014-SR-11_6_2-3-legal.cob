      *>--- conformance-case
      *> id: 2014-SR-11_6_2-3-legal
      *> rules: [2014-SR-11.6.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR3 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1623A.
       END INTERFACE I1623A.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1623 INHERITS FROM I1623A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1623A.
       END INTERFACE I1623.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1623M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1623M.
