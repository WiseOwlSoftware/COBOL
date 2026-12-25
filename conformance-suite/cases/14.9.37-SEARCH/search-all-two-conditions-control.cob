      *>--- conformance-case
      *> id: search-all-two-conditions-control
      *> rules: [SR-14.9.37.3-8, 2014-SR-14.9.34.2-6,
      *>    2002-SR-14.8.34.2-6, SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The legal program of search-all-key-index-minus,
      *> search-all-second-* and search-all-expression-uses-index: both
      *> operands on the left are keys, each subscripted by the first
      *> index-name alone, and what they are compared with is no key and
      *> does not use the index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLTWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
             10 K1 PIC 9.
                88 C1 VALUE 1.
             10 K2 PIC 9.
                88 C2 VALUE 2.
             10 K3 PIC 9.
                88 C3 VALUE 3.
             10 V  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123045607890" TO T
           SEARCH ALL E WHEN K1 (IX) = V (1) + 1
                   AND K2 (IX) = 2
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
