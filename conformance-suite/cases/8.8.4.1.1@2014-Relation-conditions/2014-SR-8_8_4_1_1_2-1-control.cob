      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-1-control
      *> rules: [2014-SR-8.8.4.1.1.2-1, 2002-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_1_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR TYPEDEF STRONG.
           05  PA PIC X(3).
       01  S1 TYPE T-PAIR.
       01  S2 TYPE T-PAIR.
       01  G.
           05  GA PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF S2 = S1
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           GOBACK.
       END PROGRAM D01-C.
