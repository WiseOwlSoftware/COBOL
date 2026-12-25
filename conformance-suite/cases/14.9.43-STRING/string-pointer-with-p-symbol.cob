      *>--- conformance-case
      *> id: string-pointer-with-p-symbol
      *> rules: [SR-14.9.43.3-7, 2002-SR-14.8.39.2-6,
      *>    2014-SR-14.9.39.2-7, 1985-SR-VI.6.25.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-pointer-with-p-symbol-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR7. identifier-4 of the marked STRING
      *> statement is described with the symbol 'P'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(3) VALUE "ABC".
       01  R PIC X(20) VALUE SPACES.
       01  P PIC 9P VALUE 10.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING S DELIMITED BY SIZE INTO R POINTER P
           DISPLAY "DONE".
           STOP RUN.
