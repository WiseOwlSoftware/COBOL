      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-alnum-descending
      *> rules: [2014-SR-13.18.63.2-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4331A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
          88 VALUES "M" THRU "B" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
