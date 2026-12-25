      *>--- conformance-case
      *> id: 2002-SR-8_4_5_7-p1
      *> rules: [2002-SR-8.4.5.7-p1, SR-8.4.6.8-p1, 2014-SR-8.4.5.7-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_7-p1-control
      *>---
      *> §2002:8.4.5.7 p1 (Scope of names). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
<<         CALL SUBP
           STOP RUN.
       END PROGRAM MAINP.
