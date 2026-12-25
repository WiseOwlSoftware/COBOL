      *>--- conformance-case
      *> id: search-varying-subscripted-by-first-of-two-indexes
      *> rules: [SR-14.9.37.3-5, 2014-SR-14.9.34.2-3,
      *>    2002-SR-14.8.34.2-3, 1985-SR-VI.6.22.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-varying-subscripted-by-first-of-two-indexes-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR5: identifier-2 "shall not be subscripted by
      *> the first or only index-name specified in the INDEXED phrase in
      *> the OCCURS clause" of identifier-1. The table has two
      *> index-names, I and J, and I is the first.
      *> Fails if only a table with one index-name is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH2IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY I J.
             10 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "122" TO T.
           SET I TO 1.
           SET J TO 1.
<<         SEARCH E VARYING K (I) AT END DISPLAY "NONE"
               WHEN K (I) = 2 DISPLAY "HIT"
           END-SEARCH.
           DISPLAY T.
           STOP RUN.
