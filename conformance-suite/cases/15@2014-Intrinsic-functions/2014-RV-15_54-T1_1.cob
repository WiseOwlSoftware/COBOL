      *>--- conformance-case
      *> id: 2014-RV-15_54-T1_1
      *> rules: [2014-RV-15.54-T1.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.54 Table 1 row 1 (Intrinsic functions). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWEDINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       01 R PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R =
             FUNCTION FACTORIAL (FUNCTION LOWEST-ALGEBRAIC (E))
           DISPLAY R
           STOP RUN.
