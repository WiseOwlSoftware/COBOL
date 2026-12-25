      *>--- conformance-case
      *> id: pb890-value-alphabet-without-through-ok
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb890-value-alphabet-without-through: the
      *> clause has a THROUGH phrase with alphanumeric literals. Y is
      *> an end of the range, X and Y stand in this order in
      *> STANDARD-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VP5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYALPH IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC X VALUE "Y".
           88  CN VALUE "X" THRU "Y" IN MYALPH.
       PROCEDURE DIVISION.
       MAIN-P.
           IF CN DISPLAY "IN".
           STOP RUN.
