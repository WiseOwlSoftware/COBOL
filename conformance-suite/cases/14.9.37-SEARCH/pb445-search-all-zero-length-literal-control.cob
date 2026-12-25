      *>--- conformance-case
      *> id: pb445-search-all-zero-length-literal-control
      *> rules: [SR-14.9.37.3-13, 2014-SR-14.9.34.2-11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb445-search-all-zero-length-literal: the literal is
      *> not of zero length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLZEROLENGTHLITER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS V
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "05aaa06bbb07ccc08ddd09eee" TO T
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN V (IX) = "ccc"
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
