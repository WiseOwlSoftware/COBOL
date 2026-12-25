      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-13-control
      *> rules: [2002-SR-12.2.7.2-13, 2014-SR-12.3.7.2-13,
      *>    SR-12.3.8.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_7_2-13: the same program without
      *> the violation. MAXI is the name of no intrinsic function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLINTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 MAXI PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
