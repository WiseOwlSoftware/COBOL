      *>--- conformance-case
      *> id: 2014-SR-8_4_2_2_2-1
      *> rules: [2014-SR-8.4.2.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.2 SR1 (Function-identifier). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FN-OMIT-WORD-RECEIVING.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 T PIC X(3).
       PROCEDURE DIVISION.
           MOVE "X" TO UPPER-CASE (A)
           DISPLAY A
           STOP RUN.
       END PROGRAM FN-OMIT-WORD-RECEIVING.
