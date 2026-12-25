      *>--- conformance-case
      *> id: pb445-search-all-condition-name-index-plus-control
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-condition-name-index-plus: no '+'
      *> follows the index-name subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMEIN.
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
           MOVE "05aaa06bbb07ccc08ddd09eee" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-IS-FIVE (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
