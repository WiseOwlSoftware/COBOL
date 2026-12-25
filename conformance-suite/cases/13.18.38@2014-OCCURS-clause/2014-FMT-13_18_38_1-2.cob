      *>--- conformance-case
      *> id: 2014-FMT-13_18_38_1-2
      *> rules: [2014-FMT-13.18.38.1, FMT-13.18.38.2,
      *>    2014-SR-13.18.38.2-8, 2014-SR-13.18.38.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.1 (OCCURS clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.38.2 SR7 lists where an index-name may stand. The
      *> dynamic-capacity table's IA and IB stand as a subscript, in
      *> SET, in the VARYING phrases of SEARCH and PERFORM and in a
      *> relation condition. The first element with KB = 2 is the
      *> second; the three values of KB are 1, 2 and 2, their sum 5.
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
               10 KA PIC 9.
               10 KB PIC 9.
               10 KC PIC 9.
               10 KD PIC 9.
       01 P PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1111" TO E4(1)
           MOVE "1231" TO E4(2)
           MOVE "1221" TO E4(3)
           SEARCH ALL E4 WHEN KA(IA) = 1 AND KB(IA) = 2
                   AND KC(IA) = 3
               SET P TO IA
               DISPLAY P(1:1)
           END-SEARCH
           SET IB TO 3
           MOVE C4 TO P
           DISPLAY P(1:1)
           SET IB TO 1
           SEARCH E4 VARYING IB
               AT END DISPLAY "NOT FOUND"
               WHEN KB(IB) = 2
                   SET P TO IB
                   DISPLAY P(1:1)
           END-SEARCH
           MOVE 0 TO P
           PERFORM VARYING IA FROM 1 BY 1 UNTIL IA > 3
               ADD KB(IA) TO P
           END-PERFORM
           DISPLAY P(1:1)
           STOP RUN.
