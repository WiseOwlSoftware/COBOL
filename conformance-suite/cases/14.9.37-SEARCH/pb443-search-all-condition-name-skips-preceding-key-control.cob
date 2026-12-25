      *>--- conformance-case
      *> id: pb443-search-all-condition-name-skips-preceding-key-control
      *> rules: [SR-14.9.37.3-11, 2014-SR-14.9.34.2-9,
      *>    2002-SR-14.8.34.2-9, 1985-SR-VI.6.22.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb443-search-all-condition-name-skips-preceding-key:
      *> the WHEN phrase refers to the condition-names of both keys.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443CN11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES
               ASCENDING KEY IS K1 K2 INDEXED BY IX.
               10  K1 PIC 99.
                   88  CN VALUE 03.
               10  K2 PIC 99.
                   88  CN VALUE 07.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "0" TO T.
           SEARCH ALL E
               AT END CONTINUE
               WHEN CN OF K1 (IX) AND CN OF K2 (IX)
                   CONTINUE
           END-SEARCH.
           DISPLAY "DONE".
           STOP RUN.
