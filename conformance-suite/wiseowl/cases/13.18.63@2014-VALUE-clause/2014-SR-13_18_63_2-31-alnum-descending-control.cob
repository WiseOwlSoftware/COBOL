      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-alnum-descending-control
      *> rules: [2014-SR-13.18.63.2-31]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4331AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "C".
          88 VALUES "B" THRU "M" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" X "]"
           STOP RUN.
