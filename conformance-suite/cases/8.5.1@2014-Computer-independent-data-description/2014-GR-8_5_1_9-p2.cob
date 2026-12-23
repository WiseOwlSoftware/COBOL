      *>--- conformance-case
      *> id: 2014-GR-8_5_1_9-p2
      *> rules: [2014-GR-8.5.1.9-p2, 2014-SR-14.9.24.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.9 p2 (Computer independent data description). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1931 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VA PIC X(2).
          05 VT PIC X(2) OCCURS DYNAMIC CAPACITY IN VC FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO V
           DISPLAY "DONE"
           STOP RUN.
