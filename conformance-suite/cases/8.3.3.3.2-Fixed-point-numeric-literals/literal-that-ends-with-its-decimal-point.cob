      *>--- conformance-case
      *> id: literal-that-ends-with-its-decimal-point
      *> rules: [1985-SR-IV.4.2.2.2.2-3, 2002-SR-8.3.1.2.2.1-3,
      *>    2014-SR-8.3.1.2.2.1-3, SR-8.3.3.3.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: literal-that-ends-with-its-decimal-point-control
      *>---
      *> §2023:8.3.3.3.2 SR3: the decimal point "may appear anywhere
      *> within the literal except as the rightmost character". A right
      *> parenthesis follows the period, so the period is no separator
      *> that ends a sentence and can only be part of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POINTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE X = (1.).
           DISPLAY "OK".
           STOP RUN.
