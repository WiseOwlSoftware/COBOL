      *>--- conformance-case
      *> id: string-sender-with-p-symbol
      *> rules: [SR-14.9.43.3-8, 2002-SR-14.8.39.2-7,
      *>    2014-SR-14.9.39.2-8, 1985-SR-VI.6.25.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-sender-with-p-symbol-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR8. The numeric sender of the marked STRING
      *> statement is described with the symbol 'P'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRSNDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(3) VALUE "ABC".
       01  R PIC X(20) VALUE SPACES.
       01  N PIC 9P VALUE 10.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING N DELIMITED BY SIZE INTO R
           DISPLAY "DONE".
           STOP RUN.
