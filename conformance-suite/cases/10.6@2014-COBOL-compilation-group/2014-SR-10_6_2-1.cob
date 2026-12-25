      *>--- conformance-case
      *> id: 2014-SR-10_6_2-1
      *> rules: [2014-SR-10.6.2-1, 2002-SR-10.5.2-1, SR-10.6.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-10_6_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:10.6.2 SR1 (COBOL compilation group). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2273 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. G1621C.
       END CLASS G1621C.
       IDENTIFICATION DIVISION.
<<     FUNCTION-ID. G1621F IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION G1621F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
