      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-10-3
      *> rules: [2014-SR-7.2.3.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.3.2 SR10 (REPLACE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2697 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==AB-== BY ==
       >>DEFINE VV AS 1
           CD-==.
       DISPLAY AB-VAL.
       STOP RUN.
