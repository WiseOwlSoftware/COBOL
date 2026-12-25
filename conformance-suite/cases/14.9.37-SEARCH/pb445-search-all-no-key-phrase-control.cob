      *>--- conformance-case
      *> id: pb445-search-all-no-key-phrase-control
      *> rules: [SR-14.9.37.3-7, 2014-SR-14.9.34.2-5,
      *>    2002-SR-14.8.34.2-5, 1985-SR-VI.6.22.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-no-key-phrase: the OCCURS clause of
      *> identifier-1 has the KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLNOKEYPHRASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01aaa02bbb03ccc04ddd05eee" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
