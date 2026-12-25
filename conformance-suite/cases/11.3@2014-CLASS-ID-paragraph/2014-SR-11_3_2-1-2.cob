      *>--- conformance-case
      *> id: 2014-SR-11_3_2-1-2
      *> rules: [2014-SR-11.3.2-1, 2002-SR-11.2.2-1, SR-11.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_3_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2014:11.3.2 SR1 (CLASS-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1794 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
<<     CLASS-ID. G1681K AS 12.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G1681K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
