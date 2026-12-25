      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-20-control
      *> rules: [2002-SR-13.16.38.2-20, 2014-SR-13.18.40.2-21,
      *>    SR-13.18.40.3-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_38_2-20: the + at the left end
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTWOPLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC +9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO X.
           DISPLAY "[" X "]".
           STOP RUN.
