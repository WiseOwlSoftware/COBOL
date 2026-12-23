      *>--- conformance-case
      *> id: 2014-FMT-13_18_38_1
      *> rules: [2014-FMT-13.18.38.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.1 (OCCURS clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF062.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 T1.
           05 E1 OCCURS 3 TIMES ASCENDING IS K1 INDEXED BY I1.
               10 K1 PIC X.
       01 T2.
           05 E2 OCCURS 1 TO 5 TIMES DEPENDING ON N
               DESCENDING IS K2 INDEXED BY I2.
               10 K2 PIC X.
       01 P PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO T1
           MOVE "cba" TO T2
           SEARCH ALL E1 WHEN K1(I1) = "b"
               SET P TO I1
               DISPLAY "f1 " P(1:1)
           END-SEARCH
           SEARCH ALL E2 WHEN K2(I2) = "a"
               SET P TO I2
               DISPLAY "f2 " P(1:1)
           END-SEARCH
           STOP RUN.
