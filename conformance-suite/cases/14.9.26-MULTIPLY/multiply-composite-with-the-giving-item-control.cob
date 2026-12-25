      *>--- conformance-case
      *> id: multiply-composite-with-the-giving-item-control
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of multiply-composite-with-the-giving-item: C has
      *> 22 digits after the decimal point, and the composite has 9 +
      *> 22 = 31 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02MCGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(9) VALUE 0.
       01 B PIC 9(9) VALUE 2.
       01 C PIC V9(22).
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY A BY B GIVING C
           MOVE C TO E
           DISPLAY "[" E "]"
           STOP RUN.
