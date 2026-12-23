      *>--- conformance-case
      *> id: 2014-RV-15_54_3-1
      *> rules: [2014-RV-15.54.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.54.3 RV1 (LOWEST-ALGEBRAIC function). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1660 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072FE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -9.99E+999.
       01 E2 PIC -9.99E+99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LOWEST-ALGEBRAIC(E) TO E
           DISPLAY E
           STOP RUN.
