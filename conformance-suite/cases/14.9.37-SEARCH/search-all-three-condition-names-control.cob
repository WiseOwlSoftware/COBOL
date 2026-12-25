      *>--- conformance-case
      *> id: search-all-three-condition-names-control
      *> rules: [SR-14.9.37.3-11, 2014-SR-14.9.34.2-9,
      *>    2002-SR-14.8.34.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of search-all-middle-condition-name-left-out:
      *> a condition-name of every key that precedes K3 in the KEY phrase
      *> is referenced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLTHCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2 K3
               INDEXED BY IX.
             10 K1 PIC 9.
                88 C1 VALUE 1.
             10 K2 PIC 9.
                88 C2 VALUE 2.
             10 K3 PIC 9.
                88 C3 VALUE 3.
             10 V  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123045607890" TO T
           SEARCH ALL E WHEN C1 (IX) AND C2 (IX) AND C3 (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
