      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-13-control
      *> rules: [2014-SR-13.18.40.2-13, SR-13.18.40.3-16,
      *>    2002-SR-13.16.38.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-13: one string of P, in the
      *> leftmost digit positions of A and in the rightmost of B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R108C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC PP9.
       01  B PIC 9PP.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 500 TO B.
           IF B = 500
               DISPLAY "FIVE HUNDRED"
           END-IF.
           STOP RUN.
