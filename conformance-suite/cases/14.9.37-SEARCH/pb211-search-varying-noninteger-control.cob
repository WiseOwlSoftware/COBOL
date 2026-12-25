      *>--- conformance-case
      *> id: pb211-search-varying-noninteger-control
      *> rules: [SR-14.9.37.3-5, 2014-SR-14.9.34.2-3,
      *>    2002-SR-14.8.34.2-3, 1985-SR-VI.6.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb211-search-varying-noninteger: identifier-2 is an
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB211N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 V PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "222" TO T
           SET IX TO 1.
           SEARCH E VARYING V AT END DISPLAY "NONE"
               WHEN K (IX) = 2 DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
