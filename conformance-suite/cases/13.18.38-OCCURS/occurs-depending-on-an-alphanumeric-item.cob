      *>--- conformance-case
      *> id: occurs-depending-on-an-alphanumeric-item
      *> rules: [SR-13.18.38.3-17, 2014-SR-13.18.38.2-17,
      *>     2002-SR-13.16.36.2-16, 1985-SR-VI.5.8.3-6, 2002-SR-5.4-2,
      *>    2014-SR-5.5-2, SR-5.5-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-depending-on-non-integer-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR17: "Data-name-1 shall describe an integer."
      *> X is alphanumeric, although it holds a digit. A compiler that
      *> looks only at the scale of a numeric item accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D414X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  X PIC X VALUE "2".
       01  R.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
