      *>--- conformance-case
      *> id: string-non-integer-delimiter-control
      *> rules: [SR-14.9.43.3-8, 2014-SR-14.9.39.2-8,
      *>    2002-SR-14.8.39.2-7, 1985-SR-VI.6.25.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The legal program of string-non-integer-delimiter and
      *> string-delimiter-with-p-symbol: the numeric delimiter is an
      *> integer. §2023:14.9.43.3 SR8. The characters before the first 1
      *> are transferred.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDNINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 1.
       01 R PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "AB12" DELIMITED BY D INTO R.
           DISPLAY R.
           STOP RUN.
