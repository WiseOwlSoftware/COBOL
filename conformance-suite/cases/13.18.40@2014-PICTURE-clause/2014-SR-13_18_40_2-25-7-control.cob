      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-25-7-control
      *> rules: [2014-SR-13.18.40.2-25, SR-13.18.40.3-27,
      *>    2002-SR-13.16.38.2-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-25-7: one +, which is no
      *> floating string, before the asterisks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3525C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +**9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
