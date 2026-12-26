      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-13-2-control
      *> rules: [2014-SR-13.18.63.2-13, 2002-SR-13.16.61.2-12,
      *>    SR-13.18.63.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_63_2-13-2: A has no JUSTIFIED
      *> clause and holds the group's value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4313BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL VALUE N"AB".
           05  A PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = N"AB" DISPLAY "AB" ELSE DISPLAY "NOT AB" END-IF
           STOP RUN.
