      *>--- conformance-case
      *> id: 2014-SR-14_9_16_2-1
      *> rules: [2002-SR-14.8.16.2-1, 2014-SR-14.9.16.2-1,
      *>    SR-14.9.17.3-1, 1985-SR-VI.6.15.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_16_2-1-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.16.2 SR1 (GO TO statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2324 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL PIC X VALUE "2".
       01 NSEL PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         GO TO P1 P2 DEPENDING ON SEL.
           DISPLAY "FELL".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
