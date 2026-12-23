      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-20
      *> rules: [2014-SR-13.18.60.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR20 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE DISPLAY.
           05  A PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = N"AB" DISPLAY "OK" END-IF.
           STOP RUN.
