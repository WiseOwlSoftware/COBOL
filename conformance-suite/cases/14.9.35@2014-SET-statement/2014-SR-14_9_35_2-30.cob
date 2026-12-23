      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-30
      *> rules: [2014-SR-14.9.35.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR30 (SET statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2113 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR30NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 6.
       01 N PIC 9.
       PROCEDURE DIVISION.
           SET CAP UP BY -1
           MOVE CAP TO N
           DISPLAY "CAP=" N
           STOP RUN.
