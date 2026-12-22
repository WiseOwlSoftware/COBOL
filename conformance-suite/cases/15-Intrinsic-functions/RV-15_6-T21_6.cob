      *>--- conformance-case
      *> id: RV-15_6-T21_6
      *> rules: [RV-15.6-T21.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6 (Intrinsic functions). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2023
      *> with COBOL0819 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(N"FF" 16 10) TO X
           STOP RUN.
