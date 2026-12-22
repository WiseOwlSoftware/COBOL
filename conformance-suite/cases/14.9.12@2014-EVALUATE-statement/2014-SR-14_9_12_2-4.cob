      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-4
      *> rules: [2014-SR-14.9.12.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.12.2 SR4 (EVALUATE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2107 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNUMERIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC A(2) VALUE "BB".
       01 LO PIC A(2) VALUE "AA".
       01 HA PIC A(2) VALUE "ZZ".
       01 HX PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE S
               WHEN LO THRU HX
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
