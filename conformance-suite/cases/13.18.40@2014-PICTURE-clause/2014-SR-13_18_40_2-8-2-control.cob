      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-8-2-control
      *> rules: [2014-SR-13.18.40.2-8, 2002-SR-13.16.38.2-9,
      *>    SR-13.18.40.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-8-2: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICONEMIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC --.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
