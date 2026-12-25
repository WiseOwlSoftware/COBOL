      *>--- conformance-case
      *> id: picture-locale-repetition-of-one
      *> rules: [SR-13.18.40.3-6, 2014-SR-13.18.40.2-6,
      *>    2002-SR-13.16.38.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of picture-locale-repetition-of-zero: the integer
      *> in the parentheses is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLZ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC Z(1)9 LOCALE IS L SIZE IS 6.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
