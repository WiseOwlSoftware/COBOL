      *>--- conformance-case
      *> id: string-zero-length-delimiter
      *> rules: [SR-14.9.43.3-3, 2014-SR-14.9.39.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: string-zero-length-delimiter-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR3. literal-2 of the marked STRING statement
      *> is of zero length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRZLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(3) VALUE "ABC".
       01  R PIC X(20) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING S DELIMITED BY "" INTO R
           DISPLAY "DONE".
           STOP RUN.
