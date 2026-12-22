      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-3
      *> rules: [2014-SR-13.18.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.2.2 SR2 (ANY LENGTH clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1542 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
      * 2014 13.18.2.2 SR2: ANY LENGTH on an elementary item that is
      * not at level 1. Refused.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING G.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALMAIN.
