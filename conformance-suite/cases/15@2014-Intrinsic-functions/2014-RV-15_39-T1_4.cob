      *>--- conformance-case
      *> id: 2014-RV-15_39-T1_4
      *> rules: [2014-RV-15.39-T1.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.39 Table 1 row 4 (Intrinsic functions). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-RV-15.39-T1.4: HIGHEST-ALGEBRAIC of a noninteger numeric
      *> item is numeric, not integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYHIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9V9.
       01 R PIC 9(6).
       01 RE PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD (
               FUNCTION HIGHEST-ALGEBRAIC (V)
               3)
           MOVE R TO RE
           DISPLAY "[" RE "]"
           STOP RUN.
