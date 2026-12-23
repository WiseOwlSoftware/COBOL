      *>--- conformance-case
      *> id: 2014-RV-15_80-p2
      *> rules: [2014-RV-15.80-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.80 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 E PIC Z(8)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL(
           FUNCTION STANDARD-DEVIATION(1 1))
           MOVE R TO E
           DISPLAY E
           STOP RUN.
