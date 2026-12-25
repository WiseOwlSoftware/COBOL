      *>--- conformance-case
      *> id: c13n2-content-alphabet-numeric-ok
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-31,
      *>    2014-SR-13.18.63.2-26, 2002-SR-13.16.61.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13n2-content-alphabet-numeric: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CANK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 N        PIC 99.
<<           88 VALUES 1 THRU 5 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
