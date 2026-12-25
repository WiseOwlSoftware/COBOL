      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-20-control
      *> rules: [SR-13.18.60.3-20, 2014-SR-13.18.60.2-20,
      *>    2002-SR-13.16.58.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_60_2-20: the group has the
      *> NATIONAL phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR20C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE NATIONAL.
           05  A PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
