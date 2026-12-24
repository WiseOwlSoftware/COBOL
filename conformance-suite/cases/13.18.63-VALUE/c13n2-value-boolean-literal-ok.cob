      *>--- conformance-case
      *> id: c13n2-value-boolean-literal-ok
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-boolean-literal: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C24E8AAD8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B PIC 1(4) VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
