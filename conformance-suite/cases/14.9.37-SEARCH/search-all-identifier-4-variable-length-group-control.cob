      *>--- conformance-case
      *> id: search-all-identifier-4-variable-length-group-control
      *> rules: [SR-14.9.37.3-12, 2014-SR-14.9.34.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> requires: [A.4.4]
      *>---
      *> Control of search-all-identifier-4-variable-length-group: the
      *> table has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRVL4.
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
               ASCENDING KEY IS KG1 KG2
               INDEXED BY IX.
             10 KG1.
                15 KA1 PIC X(3).
             10 KG2.
                15 KA2 PIC X(3).
             10 V  PIC X(3).
       01 VL.
          05 VA PIC X(3) VALUE SPACES.
          05 VT PIC X VALUE SPACE OCCURS 3.
       01 FL.
          05 FA PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "05aaa" TO T
           SEARCH ALL E
               AT END CONTINUE
               WHEN KG1 (IX) = FL
                AND KG2 (IX) = VL
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
