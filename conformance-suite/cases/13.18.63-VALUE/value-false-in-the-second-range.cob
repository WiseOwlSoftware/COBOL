      *>--- conformance-case
      *> id: value-false-in-the-second-range
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-false-between-two-ranges-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR27 a): "the value of literal-4 shall not be
      *> equal to any value in the range of any occurrence of literal-2
      *> through literal-3, inclusive." (§2002:13.16.61.2 SR19 and
      *> §2014:13.18.63.2 SR22 say the same.)
      *> Literal-4 is 7, a value of the second range. A compiler that
      *> looks at the first range alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VZ1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC 9 VALUE 7.
<<         88  CN VALUES 1 THRU 3, 6 THRU 8 WHEN SET TO FALSE IS 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
