      *>--- conformance-case
      *> id: 2014-SR-13_16_2-5
      *> rules: [2002-SR-13.14.2-5, 2014-SR-13.16.2-5, SR-13.16.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_16_2-5-ok
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR5 (Data description entry). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5BAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  B IS EXTERNAL BASED PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
