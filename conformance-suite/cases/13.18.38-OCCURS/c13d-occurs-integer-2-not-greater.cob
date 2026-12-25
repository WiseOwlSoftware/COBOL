      *>--- conformance-case
      *> id: c13d-occurs-integer-2-not-greater
      *> rules: [SR-13.18.38.3-16, 2014-SR-13.18.38.2-16,
      *>     2002-SR-13.16.36.2-15, 1985-SR-VI.5.8.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-integer-2-not-greater-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR16: integer-2 shall be greater than
      *> integer-1. Here both are 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D412.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R.
<<         05 T PIC X OCCURS 3 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
