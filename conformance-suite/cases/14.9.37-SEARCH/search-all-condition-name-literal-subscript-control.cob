      *>--- conformance-case
      *> id: search-all-condition-name-literal-subscript-control
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of search-all-condition-name-literal-subscript: the
      *> condition-name is subscripted by the first index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
                88 K-IS-FIVE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "05aaa" TO T
           SEARCH ALL E
               AT END CONTINUE
               WHEN K-IS-FIVE OF E (IX)
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
