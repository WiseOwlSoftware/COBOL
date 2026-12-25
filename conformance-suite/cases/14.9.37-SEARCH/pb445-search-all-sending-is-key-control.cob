      *>--- conformance-case
      *> id: pb445-search-all-sending-is-key-control
      *> rules: [SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-sending-is-key: the sending operand
      *> references no data item of the KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSENDINGISKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K K2
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 K2 PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "0505aaa" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 5
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
