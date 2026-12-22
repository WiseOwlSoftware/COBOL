      *>--- conformance-case
      *> id: 2014-SR-11_6_2-2-legal
      *> rules: [2014-SR-11.6.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR2 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1622A.
       END INTERFACE I1622A.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1622B INHERITS FROM I1622A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1622A.
       END INTERFACE I1622B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1622M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1622M.
