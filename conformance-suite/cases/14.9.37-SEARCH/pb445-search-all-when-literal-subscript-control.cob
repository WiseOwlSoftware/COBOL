      *>--- conformance-case
      *> id: pb445-search-all-when-literal-subscript-control
      *> rules: [SR-14.9.37.3-8, 2014-SR-14.9.34.2-6,
      *>    2002-SR-14.8.34.2-6, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-when-literal-subscript: data-name-1
      *> is subscripted by the first index-name of identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLWHENLITERALSUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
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
