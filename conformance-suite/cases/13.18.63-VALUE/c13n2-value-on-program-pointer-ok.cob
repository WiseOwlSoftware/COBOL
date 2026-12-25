      *>--- conformance-case
      *> id: c13n2-value-on-program-pointer-ok
      *> rules: [SR-13.18.63.3-9, SR-13.16.3-10, 2014-SR-13.16.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-on-program-pointer: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2D4C1DA77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
