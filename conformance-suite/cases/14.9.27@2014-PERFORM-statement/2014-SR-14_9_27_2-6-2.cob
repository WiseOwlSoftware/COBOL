      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-6-2
      *> rules: [2014-SR-14.9.27.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.2 SR6 (PERFORM statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2120 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5887.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC 9 VALUE 2.
       01 T.
          05 E PIC 9 OCCURS 3 INDEXED BY IX.
       01 V PIC 9V9 VALUE 1.
       01 N PIC 9 VALUE 2.
       01 I PIC 99.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           PERFORM VARYING I FROM IX BY V UNTIL I > 2
               CONTINUE
           END-PERFORM
           STOP RUN.
