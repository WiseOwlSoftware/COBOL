      *>--- conformance-case
      *> id: 2002-GR-8_5_2_5-p1-2
      *> rules: [2002-GR-8.5.2.5-p1, 2014-GR-8.5.2.5-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.5 p1 (Class and category of data items and
      *> literals). A refusal: the rule forbids line 8 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL0869 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P0 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P0 TO NULL
           IF P0 = 5
               DISPLAY "EQ"
           END-IF
           STOP RUN.
