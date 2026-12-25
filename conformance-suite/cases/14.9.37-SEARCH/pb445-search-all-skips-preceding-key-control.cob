      *>--- conformance-case
      *> id: pb445-search-all-skips-preceding-key-control
      *> rules: [SR-14.9.37.3-11, 2014-SR-14.9.34.2-9,
      *>    2002-SR-14.8.34.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-skips-preceding-key: the preceding
      *> data-name of the KEY phrase is referenced too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSKIPSPRECEDINGK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K K2
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 K2 PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0505aaa0606bbb0707ccc0808ddd0909eee" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 05 AND K2 (IX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
