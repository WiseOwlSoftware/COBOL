      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-1
      *> rules: [2002-SR-14.8.40.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR1 (SUBTRACT statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBC3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC S9(20) VALUE 1.
          05 B PIC SV9(12) VALUE 0.25.
       01 G2.
          05 A PIC S9(20) VALUE 10.
          05 B PIC SV9(12) VALUE 0.5.
       01 G3.
          05 A PIC SV9(12) VALUE 0.5.
       01 AE PIC -9(2).
       01 BE PIC -.9(2).
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING G3 FROM G2.
           MOVE A OF G2 TO AE
           MOVE B OF G2 TO BE
           DISPLAY AE " " BE
           STOP RUN.
