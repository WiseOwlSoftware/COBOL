      *>--- conformance-case
      *> id: value-false-equals-lower-end-of-range
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-false-in-numeric-range-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR27: "The value of literal-4 shall not be
      *> equal to the value of any occurrence of literal-2." (§2002:
      *> 13.16.61.2 SR19 and §2014:13.18.63.2 SR22 say the same.)
      *> Literal-4 and literal-2 are both 1, and literal-2 begins a
      *> range. A compiler that compares literal-4 with single values
      *> alone and takes the inside of a range without its ends accepts
      *> it. That the ends belong to the range is shown by
      *> value-false-equals-upper-end-of-range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VK2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9 VALUE 1.
<<        88 CN VALUE 1 THRU 3 WHEN SET TO FALSE IS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
