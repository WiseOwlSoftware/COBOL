      *>--- conformance-case
      *> id: content-entry-alphabet-without-through-ok
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-alphabet-without-through: the
      *> entry has a THROUGH phrase with alphanumeric literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNTNOTHC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V2 PIC X.
           88  VALUES "A" THRU "C" IN AA VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
