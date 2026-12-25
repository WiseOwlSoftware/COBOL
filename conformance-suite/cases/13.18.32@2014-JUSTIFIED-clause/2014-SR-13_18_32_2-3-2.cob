      *>--- conformance-case
      *> id: 2014-SR-13_18_32_2-3-2
      *> rules: [2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3,
      *>    SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-13_18_32_2-3-2-ok
      *> source-format: fixed
      *>---
      *> §2014:13.18.32.2 SR3 (JUSTIFIED clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2405 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. J3NUMED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC ZZ9 JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
