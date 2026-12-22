      *>--- conformance-case
      *> id: 2014-SR-12_3_6_2-9
      *> rules: [2014-SR-12.3.6.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR9 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1639 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDONLY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(20).
       PROCEDURE DIVISION.
      *> violating line: ordering-name-1 outside STANDARD-COMPARE
           MOVE OT1 TO X
           STOP RUN.
