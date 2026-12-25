      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-1-2-control
      *> rules: [2014-SR-8.8.4.1.1.2-1, 2002-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_1_2-1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1-STRONG-LITERAL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-P TYPEDEF STRONG.
           05  PA PIC X(3).
       01  S1 TYPE T-P.
       01  S2 TYPE T-P.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO PA OF S1 PA OF S2
           IF S1 = S2
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           STOP RUN.
