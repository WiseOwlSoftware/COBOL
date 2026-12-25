      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-25-3-control
      *> rules: [2014-SR-13.18.40.2-25, 2002-SR-13.16.38.2-24]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-25-3: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTWOFLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC -$$9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
