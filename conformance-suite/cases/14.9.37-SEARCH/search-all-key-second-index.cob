      *>--- conformance-case
      *> id: search-all-key-second-index
      *> rules: [SR-14.9.37.3-8, 2014-SR-14.9.34.2-6,
      *>    2002-SR-14.8.34.2-6, 1985-SR-VI.6.22.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-all-key-second-index-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR8. The key of the WHEN phrase is subscripted
      *> by the second index-name of the table, not by the first.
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
<<         SEARCH ALL E
               AT END CONTINUE
               WHEN K OF E (IY) = 05
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
