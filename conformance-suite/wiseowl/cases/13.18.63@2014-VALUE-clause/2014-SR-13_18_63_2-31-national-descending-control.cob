      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-national-descending-control
      *> rules: [2014-SR-13.18.63.2-31]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4325.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N VALUE N"C".
          88 VALUES N"B" THRU N"M" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" X "]"
           STOP RUN.
