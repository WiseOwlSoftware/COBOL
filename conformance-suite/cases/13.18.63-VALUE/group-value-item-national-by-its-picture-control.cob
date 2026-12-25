      *>--- conformance-case
      *> id: group-value-item-national-by-its-picture-control
      *> rules: [SR-13.18.63.3-14, 2014-SR-13.18.63.2-13,
      *>    2002-SR-13.16.61.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-value-item-national-by-its-picture: Y is
      *> of usage DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GVNPICC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "AB".
          05 X PIC X(2).
          05 Y PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" X "]"
           STOP RUN.
