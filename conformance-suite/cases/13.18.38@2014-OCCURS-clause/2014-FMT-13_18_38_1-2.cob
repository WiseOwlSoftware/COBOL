      *>--- conformance-case
      *> id: 2014-FMT-13_18_38_1-2
      *> rules: [2014-FMT-13.18.38.1]
      *> accept: [2014]
      *> requires: [2014-A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.1 (OCCURS clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF063.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T4.
           05 E4 OCCURS DYNAMIC CAPACITY C4 FROM 3 TO 9 INITIALIZED
               ASCENDING KA KB
               DESCENDING KEY KC
               ASCENDING IS KD
               INDEXED IA IB.
               10 KA PIC X.
               10 KB PIC X.
               10 KC PIC X.
               10 KD PIC X.
       01 P PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aaaa" TO E4(1)
           MOVE "abca" TO E4(2)
           MOVE "abba" TO E4(3)
           SEARCH ALL E4 WHEN KA(IA) = "a" AND KB(IA) = "b"
                   AND KC(IA) = "c"
               SET P TO IA
               DISPLAY P(1:1)
           END-SEARCH
           SET IB TO 3
           MOVE C4 TO P
           DISPLAY P(1:1)
           STOP RUN.
