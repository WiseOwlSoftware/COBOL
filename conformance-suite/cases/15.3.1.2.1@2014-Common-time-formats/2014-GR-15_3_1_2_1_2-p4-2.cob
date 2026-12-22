      *>--- conformance-case
      *> id: 2014-GR-15_3_1_2_1_2-p4-2
      *> rules: [2014-GR-15.3.1.2.1.2-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.1.2 p4 (Common time formats). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1631 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r2
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPERIOD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hhmmss.ss" 3600) TO T
           STOP RUN.
