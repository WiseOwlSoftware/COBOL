      *>--- conformance-case
      *> id: 2014-GR-13_18_5_3-4
      *> rules: [2014-GR-13.18.5.3-4, 2014-GR-8.6.4-p2,
      *>    2014-GR-8.6.4-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.5.3 GR4 (BASED clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSGR.
      * 2014 13.18.5.3 GR4: the subject of a based entry as a receiving
      * item while its address is that of storage FREE has released.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "WWWW".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 G BASED.
          05 A PIC X(2).
          05 B PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       H-P.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
       >>TURN EC-BOUND-PTR CHECKING ON
           ALLOCATE 4 CHARACTERS RETURNING P
           SET ADDRESS OF G TO P
           MOVE "LIVE" TO G
           DISPLAY "G=" G
           SET Q TO P
           FREE P
           SET ADDRESS OF G TO Q
           DISPLAY "RECEIVED"
           MOVE "DEAD" TO G
           DISPLAY "SENT"
           MOVE G TO W
           DISPLAY "W=" W
           STOP RUN.
