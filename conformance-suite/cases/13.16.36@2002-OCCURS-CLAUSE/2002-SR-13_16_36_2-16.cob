      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-16
      *> rules: [2002-SR-13.16.36.2-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR16 (OCCURS clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0852 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 3.
       01 CNTF PIC 9V9 VALUE 3.
       01 TBL.
           05 ELEM PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNTF.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
