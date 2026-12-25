      *>--- conformance-case
      *> id: string-zero-length-delimiter-control
      *> rules: [SR-14.9.43.3-3, 2014-SR-14.9.39.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of string-zero-length-delimiter: literal-2 is not of
      *> zero length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRZLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(3) VALUE "ABC".
       01  R PIC X(20) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING S DELIMITED BY "," INTO R
           DISPLAY "DONE".
           STOP RUN.
