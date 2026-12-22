      *>--- conformance-case
      *> id: 2014-SR-14_9_1_2-6-2
      *> rules: [2014-SR-14.9.1.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.1.2 SR6 (ACCEPT statement). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1691 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACSR6C.
      *> Refused (COBOL1691): identifier-1 holds a dynamic-capacity
      *> table.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X DYNAMIC LENGTH LIMIT 4.
       01 C.
          05 E OCCURS DYNAMIC.
             10 EE PIC X.
       01 S SAME AS G.
       01 F.
          05 FA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT C.
           STOP RUN.
