      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-8-2
      *> rules: [2014-SR-14.9.4.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR8 (CALL statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1683 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S8V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"11110000" TO V(2)
           CALL "S8VS" RETURNING V(2)(1:I)
           DISPLAY V(2)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S8VS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       S1.
           MOVE B"10100101" TO L
           GOBACK.
       END PROGRAM S8VS.
       END PROGRAM S8V.
