      *>--- conformance-case
      *> id: pb445-search-all-sending-uses-index-control
      *> rules: [SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-sending-uses-index: the sending
      *> operand is not subscripted by the first index-name of
      *> identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSENDINGUSESINDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0505 0606 0707 0808 0909 " TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = V (1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
