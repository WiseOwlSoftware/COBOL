      *>--- conformance-case
      *> id: 2014-SR-13_18_18_2-3
      *> rules: [2014-SR-13.18.18.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.18.2 SR3 (DESTINATION clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9097 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC X DESTINATION G-OUT(L-P:1).
       01 G-OUT IS GLOBAL PIC X(3).
       01 L-P        PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
