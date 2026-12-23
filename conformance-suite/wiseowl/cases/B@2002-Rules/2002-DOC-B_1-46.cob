      *>--- conformance-case
      *> id: 2002-DOC-B_1-46
      *> rules: [2002-DOC-B.1-46, 2014-DOC-A.1-58]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2002 8.8.1.3.6 GR2e: for an exponent not covered by
      *> GR2a-d the value is implementor-defined; docs/conformance
      *> 2002-DOC-B.1-46 gives it (32-digit square-and-multiply for an
      *> integer exponent; SQRT for 1/2, exp(b ln a) otherwise). A
      *> negative base with a non-integer exponent is a size error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B146.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(10)V9(20).
       PROCEDURE DIVISION.
           COMPUTE R = 2 ** 0.5
           DISPLAY R
           COMPUTE R = 2 ** 1.5
           DISPLAY R
           COMPUTE R = 9 ** 0.5
           DISPLAY R
           COMPUTE R = 1.1 ** 10
           DISPLAY R
           COMPUTE R = 3 ** -2
           DISPLAY R
           COMPUTE R = (-8) ** (1 / 3)
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
