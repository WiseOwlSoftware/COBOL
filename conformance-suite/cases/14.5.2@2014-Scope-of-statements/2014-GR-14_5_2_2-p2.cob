      *>--- conformance-case
      *> id: 2014-GR-14_5_2_2-p2
      *> rules: [2014-GR-14.5.2.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.5.2.2 p2 (Scope of statements). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = 1
               ADD 1 TO B ON SIZE ERROR DISPLAY "SE"
           ELSE
               DISPLAY "E"
               NOT ON SIZE ERROR DISPLAY "NSE"
           END-IF
           STOP RUN.
