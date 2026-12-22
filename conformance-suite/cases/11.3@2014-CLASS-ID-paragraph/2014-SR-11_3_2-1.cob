      *>--- conformance-case
      *> id: 2014-SR-11_3_2-1
      *> rules: [2014-SR-11.3.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.3.2 SR1 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K AS "G1681NAT".
       PROCEDURE DIVISION.
           INVOKE K "HELLO"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. G1681K AS N"G1681NAT".
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G1681K.
