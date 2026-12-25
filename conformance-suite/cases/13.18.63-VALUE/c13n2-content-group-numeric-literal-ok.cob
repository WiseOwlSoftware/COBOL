      *>--- conformance-case
      *> id: c13n2-content-group-numeric-literal-ok
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-13, SR-13.18.63.3-4,
      *>    2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4, 2002-SR-13.16.61.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13n2-content-group-numeric-literal: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CGNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
<<           88 VALUE "12" INVALID.
             10 A      PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
