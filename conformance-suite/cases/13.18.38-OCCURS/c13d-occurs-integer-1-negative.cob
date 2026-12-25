      *>--- conformance-case
      *> id: c13d-occurs-integer-1-negative
      *> rules: [SR-13.18.38.3-16, 2014-SR-13.18.38.2-16,
      *>     2002-SR-13.16.36.2-15, 1985-SR-VI.5.8.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-integer-1-negative-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR16: integer-1 shall be greater than or
      *> equal to zero. Here it is -1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D413.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05 T PIC X OCCURS -1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
