      *>--- conformance-case
      *> id: 2002-SR-11_2_2-9-2
      *> rules: [2002-SR-11.2.2-9, 2014-SR-11.3.2-8, SR-11.3.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-11_2_2-9-2-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.2.2 SR9 (CLASS-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2239 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
<<     CLASS-ID. Box USING Elem.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPRG.
