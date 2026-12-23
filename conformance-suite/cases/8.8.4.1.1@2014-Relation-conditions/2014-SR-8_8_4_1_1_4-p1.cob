      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_4-p1
      *> rules: [2014-SR-8.8.4.1.1.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.4 p1 (Relation conditions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2532 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONINTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X(4) VALUE "0012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF 1.5 = XA DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
