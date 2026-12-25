      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-13-3-control
      *> rules: [SR-13.18.63.3-14, 2014-SR-13.18.63.2-13,
      *>    2002-SR-13.16.61.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_63_2-13-3: the group H has usage
      *> DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4313CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "1".
          05 H USAGE DISPLAY.
             10 A PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" G "]"
           STOP RUN.
