      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-5-control
      *> rules: [2002-SR-13.16.42.2-5, 2014-SR-13.18.44.2-4,
      *>    SR-13.18.44.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_42_2-5: the same program without
      *> the violation. D redefines nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDLOWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 G.
             10 B PIC XX.
          05 C.
<<           10 D PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
