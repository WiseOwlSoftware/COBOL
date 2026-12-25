      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-23-2-control
      *> rules: [2014-SR-13.18.40.2-23, 2002-SR-13.16.38.2-22]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-23-2: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICDBMIDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999DB.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
