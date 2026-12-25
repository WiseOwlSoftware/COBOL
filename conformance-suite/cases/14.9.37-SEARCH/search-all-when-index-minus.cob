      *>--- conformance-case
      *> id: search-all-when-index-minus
      *> rules: [2002-SR-14.8.34.2-6, 2014-SR-14.9.34.2-6,
      *>    SR-14.9.37.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb445-search-all-when-index-plus-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR8 (§2014:14.9.34.2 SR6, §2002:14.8.34.2
      *> SR6): "The index-name subscript shall not be followed by a '+'
      *> or a '-'." The marked line has a '-'. Fails if it is accepted
      *> in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SAMIN.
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
           MOVE "01aaa02bbb03ccc04ddd05eee" TO T
<<         SEARCH ALL E WHEN K (IX - 1) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
