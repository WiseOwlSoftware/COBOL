      *>--- conformance-case
      *> id: search-varying-subscripted-by-first-of-two-indexes-control
      *> rules: [SR-14.9.37.3-5, 2014-SR-14.9.34.2-3,
      *>    2002-SR-14.8.34.2-3, 1985-SR-VI.6.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of search-varying-subscripted-by-first-of-two-indexes:
      *> identifier-2 is subscripted by J, the second index-name of the
      *> table, which the rule does not name.
      *> K (I) is 1 at I = 1, so I and K (J), J being 1, are both
      *> incremented by 1; at I = 2 K (I) is 2. K (1) is then 2.
      *> Fails if every index-name of the table is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH2IXC.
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
           SEARCH E VARYING K (J) AT END DISPLAY "NONE"
               WHEN K (I) = 2 DISPLAY "HIT"
           END-SEARCH.
           DISPLAY T.
           STOP RUN.
