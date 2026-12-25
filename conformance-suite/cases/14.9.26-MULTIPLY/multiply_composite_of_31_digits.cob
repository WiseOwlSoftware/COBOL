      *>--- conformance-case
      *> id: multiply_composite_of_31_digits
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of multiply-composite-of-32-digits: B has 19
      *> integer places, so the composite has the 31 digits that are
      *> permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULCMP31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE 0.5.
       01 B PIC 9(19) VALUE 2.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY A BY B
           MOVE B TO E
           DISPLAY "[" E "]"
           STOP RUN.
