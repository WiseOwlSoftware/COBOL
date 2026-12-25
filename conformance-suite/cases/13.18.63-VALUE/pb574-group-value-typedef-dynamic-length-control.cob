      *>--- conformance-case
      *> id: pb574-group-value-typedef-dynamic-length-control
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb574-group-value-typedef-dynamic-length: D has
      *> a fixed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB574N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 G.
             10 D PIC X(2).
       01 R TYPE T VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY D OF R
           STOP RUN.
