      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-national-descending
      *> rules: [2014-SR-13.18.63.2-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4324.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N.
          88 VALUES N"M" THRU N"B" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
