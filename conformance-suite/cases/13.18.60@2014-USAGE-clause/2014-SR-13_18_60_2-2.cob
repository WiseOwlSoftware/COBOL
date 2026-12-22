      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-2
      *> rules: [2014-SR-13.18.60.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR2 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1927 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE DISPLAY.
           05  M USAGE NATIONAL.
               10  A PIC 9(4) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 12 DISPLAY "OK" END-IF.
           STOP RUN.
