      *>--- conformance-case
      *> id: search-all-condition-name-second-index
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: search-all-condition-name-second-index-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR9. The condition-name of the WHEN phrase is
      *> subscripted by the second index-name of the table, not by the
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX IY.
             10 K  PIC 9(2).
                88 K-IS-FIVE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "05aaa" TO T
<<         SEARCH ALL E
               AT END CONTINUE
               WHEN K-IS-FIVE OF E (IY)
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
