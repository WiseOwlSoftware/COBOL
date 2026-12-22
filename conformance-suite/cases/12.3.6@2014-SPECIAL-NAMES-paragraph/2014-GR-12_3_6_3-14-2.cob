      *>--- conformance-case
      *> id: 2014-GR-12_3_6_3-14-2
      *> rules: [2014-GR-12.3.6.3-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.3 GR14 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0895 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G14P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V99.
       PROCEDURE DIVISION.
           MOVE 12.5 TO N
           STOP RUN.
