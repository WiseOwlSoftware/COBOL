      *>--- conformance-case
      *> id: c13n2-value-false-in-numeric-range
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-false-in-numeric-range-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR27: "The value of literal-4 shall not be equal
      *> to the value of any occurrence of literal-2. When the THROUGH
      *> phrase is specified ... the value of literal-4 shall not be equal
      *> to ... any value in the range of any occurrence of literal-2
      *> through literal-3, inclusive." (§2002:13.16.61.2 SR19 and
      *> §2014:13.18.63.2 SR22 say the same.)
      *> This leg (a): literal-4 (2) lies in the numeric range 1 THRU 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C29152BE9B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9 VALUE 1.
<<        88 CN VALUE 1 THRU 3 WHEN SET TO FALSE IS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
