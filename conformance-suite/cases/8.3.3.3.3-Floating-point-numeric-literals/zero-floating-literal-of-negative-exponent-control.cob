      *>--- conformance-case
      *> id: zero-floating-literal-of-negative-exponent-control
      *> rules: [2002-SR-8.3.1.2.2.2-4, 2014-SR-8.3.1.2.2.2-4,
      *>    SR-8.3.3.3.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of zero-floating-literal-of-negative-exponent: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEREXP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0.0E+0 TO X.
           DISPLAY "OK".
           STOP RUN.
