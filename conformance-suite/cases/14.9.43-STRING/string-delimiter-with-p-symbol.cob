      *>--- conformance-case
      *> id: string-delimiter-with-p-symbol
      *> rules: [SR-14.9.43.3-8, 2014-SR-14.9.39.2-8,
      *>    2002-SR-14.8.39.2-7, 1985-SR-VI.6.25.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-non-integer-delimiter-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR8: "Where identifier-1 or identifier-2 is an
      *> elementary numeric data item, it shall be described as an
      *> integer without the symbol 'P' in its picture character-string."
      *> D, identifier-2, is an integer with the symbol 'P'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDPSYM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9P VALUE 10.
       01 R PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING "AB12" DELIMITED BY D INTO R.
           DISPLAY R.
           STOP RUN.
