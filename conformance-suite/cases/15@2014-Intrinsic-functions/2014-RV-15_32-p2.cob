      *>--- conformance-case
      *> id: 2014-RV-15_32-p2
      *> rules: [2014-RV-15.32-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.32 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-RV-15.32-p2: EXP10 is numeric, so it may not stand where
      *> an integer operand is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYE10R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6).
       01 RE PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD (
               FUNCTION EXP10 (0.5)
               3)
           MOVE R TO RE
           DISPLAY "[" RE "]"
           STOP RUN.
