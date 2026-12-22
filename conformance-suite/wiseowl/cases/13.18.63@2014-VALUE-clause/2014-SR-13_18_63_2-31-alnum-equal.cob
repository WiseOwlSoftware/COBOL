      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-alnum-equal
      *> rules: [2014-SR-13.18.63.2-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4331B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
          88 VALUES "B" THRU "B" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
