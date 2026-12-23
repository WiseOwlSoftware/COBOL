      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-10-10
      *> rules: [2014-SR-14.9.12.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.12.2 SR10 (EVALUATE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1634 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 Z PIC 9 VALUE 5.
       01 BI PIC 1(2) VALUE B"01".
       01 BJ PIC 1(2) VALUE B"01".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE BI B-AND BJ
             WHEN 1 THRU 9 DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
