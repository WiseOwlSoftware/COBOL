      *>--- conformance-case
      *> id: c13n2-value-subscript-data-name-ok
      *> rules: [2002-SR-13.16.61.2-15, 2014-SR-13.18.63.2-16,
      *>    SR-13.18.63.3-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-subscript-data-name: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2FB8D98D6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       01 A.
          05 E PIC X OCCURS 4 VALUE "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
