      *>--- conformance-case
      *> id: 2014-SR-8_4_1_2_2-2
      *> rules: [2014-SR-8.4.1.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.1.2.2 SR2 (Subscripts). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2096 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 ENT OCCURS 2.
               10 V PIC 9 VALUE 1.
                   88 V-ONE VALUE 1.
       01 PLAIN PIC 9 VALUE 1.
           88 P-ONE VALUE 1.
       PROCEDURE DIVISION.
           IF P-ONE (1)
               DISPLAY "ONE"
           END-IF.
           STOP RUN.
