      *>--- conformance-case
      *> id: string-pointer-with-p-symbol-control
      *> rules: [SR-14.9.43.3-7, 2002-SR-14.8.39.2-6,
      *>    2014-SR-14.9.39.2-7, 1985-SR-VI.6.25.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of string-pointer-with-p-symbol: the PICTURE of
      *> identifier-4 has no symbol 'P'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(3) VALUE "ABC".
       01  R PIC X(20) VALUE SPACES.
       01  P PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING S DELIMITED BY SIZE INTO R POINTER P
           DISPLAY "DONE".
           STOP RUN.
