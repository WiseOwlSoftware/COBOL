      *>--- conformance-case
      *> id: pb445-search-all-condition-name-not-key-control
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-condition-name-not-key: the
      *> condition tests a data item named in the KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMENO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
                88 V-IS-CCC VALUE "ccc".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "05ccc06ccc07ccc08ccc09ccc" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
