      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-3-2
      *> rules: [2014-GR-13.18.38.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.3 GR3 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
      *> signed numeric keys are ordered and searched algebraically.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC S9.
       01 J PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO K (1). MOVE -5 TO K (2). MOVE 0 TO K (3).
           MOVE -1 TO K (4). MOVE 2 TO K (5).
           SORT E.
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = -5 SET J TO IX DISPLAY "-5 AT " J
           END-SEARCH.
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = 3 SET J TO IX DISPLAY "3 AT " J
           END-SEARCH.
           STOP RUN.
