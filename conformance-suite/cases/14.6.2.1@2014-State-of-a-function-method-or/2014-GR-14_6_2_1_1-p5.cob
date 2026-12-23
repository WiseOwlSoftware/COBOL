      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_1-p5
      *> rules: [2014-GR-14.6.2.1.1-p5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.1.1 p5 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P5F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       01 LO PIC X VALUE LOW-VALUE.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       F-P.
           IF A > B MOVE "REV" TO R ELSE MOVE "NAT" TO R END-IF
           DISPLAY "LO " LO.
       END FUNCTION P5F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P5F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       PROCEDURE DIVISION.
       M-P.
           IF FUNCTION P5F = "REV" AND A < B
               DISPLAY "OK"
           ELSE
               DISPLAY "BAD"
           END-IF
           IF A < B AND FUNCTION P5F = "REV" AND A < B
               DISPLAY "OK"
           ELSE
               DISPLAY "BAD"
           END-IF.
       END PROGRAM P5M.
