      *>--- conformance-case
      *> id: 2014-RV-15_6-T22_18-2
      *> rules: [2014-RV-15.6-T22.18, 2014-FMT-15.24.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 18 (Intrinsic functions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1504 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r34 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 N-E PIC ZZZ9.
       01 R PIC 9V9(5).
       01 R-E PIC 9.9(5).
       01 X PIC X(12).
       01 V PIC 9(4)V9 VALUE 1995.5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION E (1)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
