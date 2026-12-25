      *>--- conformance-case
      *> id: search-all-key-second-index-control
      *> rules: [SR-14.9.37.3-8, 2014-SR-14.9.34.2-6,
      *>    2002-SR-14.8.34.2-6, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of search-all-key-second-index: the qualified key is
      *> subscripted by the first index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRKSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX IY.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "05aaa" TO T
           SEARCH ALL E
               AT END CONTINUE
               WHEN K OF E (IX) = 05
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
