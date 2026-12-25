      *>--- conformance-case
      *> id: usage-display-of-an-implied-picture-n-control
      *> rules: [SR-13.18.60.3-20, 2014-SR-13.18.60.2-20,
      *>    2002-SR-13.16.58.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of usage-display-of-an-implied-picture-n: the same
      *> program without the violation. The usage is NATIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPNNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X USAGE NATIONAL VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
