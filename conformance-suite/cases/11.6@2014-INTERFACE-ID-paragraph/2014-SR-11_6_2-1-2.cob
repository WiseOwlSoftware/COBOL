      *>--- conformance-case
      *> id: 2014-SR-11_6_2-1-2
      *> rules: [2014-SR-11.6.2-1, 2002-SR-11.5.2-1, SR-11.6.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_6_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2014:11.6.2 SR1 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1794 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. I1621 AS 123.
       END INTERFACE I1621.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1621M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1621M.
