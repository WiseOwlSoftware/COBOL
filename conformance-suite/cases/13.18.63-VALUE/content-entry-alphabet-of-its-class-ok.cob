      *>--- conformance-case
      *> id: content-entry-alphabet-of-its-class-ok
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> content-entry-national-range-alphanumeric-alphabet and
      *> content-entry-alphanumeric-range-national-alphabet: each
      *> alphabet is of the class of the literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC N.
           88  VALUES N"A" THRU N"C" IN AN VALID.
       01  V2 PIC X.
           88  VALUES "A" THRU "C" IN AA VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
