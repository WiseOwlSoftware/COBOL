      *>--- conformance-case
      *> id: c13n2-content-boolean-alnum-literal-ok
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-10,
      *>    2014-SR-13.18.63.2-6, 2002-SR-13.16.61.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13n2-content-boolean-alnum-literal: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CBLK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 B        PIC 1(4).
<<           88 VALUE B"1010" INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
