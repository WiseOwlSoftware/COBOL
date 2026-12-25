      *>--- conformance-case
      *> id: search-all-second-literal-zero-length
      *> rules: [SR-14.9.37.3-13, 2014-SR-14.9.34.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: search-all-second-literal-zero-length-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR13. The literal of the second condition of
      *> the WHEN phrase, literal-2, is a zero-length literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRZL2.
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
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
             10 K1 PIC X(2).
             10 K2 PIC X(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "05aaa" TO T
<<         SEARCH ALL E
               AT END CONTINUE
               WHEN K1 (IX) = "05" AND K2 (IX) = ""
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE".
           STOP RUN.
