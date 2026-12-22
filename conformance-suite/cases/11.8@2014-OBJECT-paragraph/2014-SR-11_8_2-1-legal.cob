      *>--- conformance-case
      *> id: 2014-SR-11_8_2-1-legal
      *> rules: [2014-SR-11.8.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.8.2 SR1 (OBJECT paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1821.
       END INTERFACE I1821.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1821.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1821.
       END OBJECT.
       END CLASS K1821.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1821M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1821M.
