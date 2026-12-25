      *>--- conformance-case
      *> id: pb445-search-all-condition-name-multivalue-control
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-condition-name-multivalue: the
      *> condition-name has a single value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMEMU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
                88 K-RANGE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "05aaa06bbb07ccc08ddd09eee" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-RANGE (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
