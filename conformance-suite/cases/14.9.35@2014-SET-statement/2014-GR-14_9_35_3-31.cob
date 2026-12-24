      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-31
      *> rules: [2014-GR-14.9.35.3-31]
      *> accept: [2014]
      *> requires: [2014-A.4.3, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR31 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR31ARMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 3 TO 8
             ASCENDING KEY E INDEXED BY IX.
       01 H.
          05 F PIC 9 OCCURS DYNAMIC CAPACITY IN CAP2 FROM 1 TO 8.
       01 N PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-SEARCH.
       S-H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1 TO E (1)
           MOVE 2 TO E (2)
           MOVE 3 TO E (3)
           SEARCH ALL E
               WHEN E (IX) = 2
                   SET CAP2 TO 5
                   SET CAP TO 6
           END-SEARCH
           MOVE CAP TO N
           DISPLAY "CAP=" N
           MOVE CAP2 TO N
           DISPLAY "CAP2=" N
           STOP RUN.
