      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-7-4
      *> rules: [2014-SR-7.2.3.2-7, SR-7.2.4.3-7, 2002-SR-7.1.3.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rule at the other editions: 2002 7.1.3.2 SR7, 2023
      *> 7.2.4.3 SR7.
      *> §2014:7.2.3.2 SR7 (REPLACE statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7N2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==QZ-== BY ==N"CD"==.
       DISPLAY AB-VAL.
       STOP RUN.
