      *>--- conformance-case
      *> id: 2014-SR-10_6_2-4-3
      *> rules: [2014-SR-10.6.2-4, 2002-SR-10.5.2-5, SR-10.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-10_6_2-4-3-control
      *> source-format: fixed
      *>---
      *> §2014:10.6.2 SR4 (COBOL compilation group). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2272 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1624P IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     OBJECT-COMPUTER. PC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM G1624P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
