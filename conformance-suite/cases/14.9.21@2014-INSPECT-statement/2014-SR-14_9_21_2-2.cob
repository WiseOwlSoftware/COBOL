      *>--- conformance-case
      *> id: 2014-SR-14_9_21_2-2
      *> rules: [2014-SR-14.9.21.2-2, 2002-SR-14.8.21.2-2,
      *>    SR-14.9.22.3-2, 1985-SR-VI.6.18.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_21_2-2-control
      *>---
      *> §2014:14.9.21.2 SR2 (INSPECT statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0847 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B-GRPID3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 G.
          05 F PIC X.
       01 CT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT S TALLYING CT FOR ALL G
           STOP RUN.
