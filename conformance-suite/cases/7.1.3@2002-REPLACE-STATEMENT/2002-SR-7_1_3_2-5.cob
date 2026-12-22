      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-5
      *> rules: [2002-SR-7.1.3.2-5, 2014-SR-7.2.3.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR5 (REPLACE statement). A refusal: the rule
      *> forbids line 3 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLTEST.
       REPLACE LEADING ==AB CD== BY ==XY==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       PROCEDURE DIVISION.
           DISPLAY AB-VAL.
           STOP RUN.
