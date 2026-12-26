      *>--- conformance-case
      *> id: string-only-literal-is-national-control
      *> rules: [2002-SR-14.8.39.2-1, 2014-SR-14.9.39.2-1,
      *>    SR-14.9.43.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of string-only-literal-is-national: literal-1 is
      *> an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOLINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6) VALUE ALL "-".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "AB" DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
