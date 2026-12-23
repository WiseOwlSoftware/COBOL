      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-6
      *> rules: [2014-SR-13.18.38.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR6 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33K6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY G INDEXED BY IX.
             10 G.
                15 E PIC 9 OCCURS 2.
             10 V PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "11A12B21C" TO R.
           SEARCH ALL T AT END DISPLAY "NONE"
               WHEN G (IX) = "12" DISPLAY "FOUND " V (IX)
           END-SEARCH.
           SEARCH ALL T AT END DISPLAY "NONE"
               WHEN G (IX) = "13" DISPLAY "FOUND " V (IX)
           END-SEARCH.
           STOP RUN.
