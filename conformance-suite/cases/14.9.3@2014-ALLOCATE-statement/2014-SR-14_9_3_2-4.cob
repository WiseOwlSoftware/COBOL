      *>--- conformance-case
      *> id: 2014-SR-14_9_3_2-4
      *> rules: [2014-SR-14.9.3.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.3.2 SR4 (ALLOCATE statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0869 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALS4C.
      *> Refused (COBOL0869): data-name-1 is not specified.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF.
          05 F PIC 9(4).
       01 TB TYPEDEF.
          05 F PIC 9(4).
       01 PA TYPEDEF USAGE POINTER TO TA.
       01 QA TYPE PA.
       01 VA TYPE TA BASED.
       01 VB TYPE TB BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE 4 CHARACTERS RETURNING QA.
           STOP RUN.
