      *>--- conformance-case
      *> id: pb7980-false-float-in-range
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>     2002-SR-13.16.61.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A floating-point FALSE literal in a range.
      *> "The value of literal-4 shall not be equal to the value of
      *> any occurrence of literal-2" (§2002:13.16.61.2 SR19,
      *> §2014:13.18.63.2 SR22, §2023:13.18.63.3 SR27), nor lie in a
      *> THROUGH range. "The value of a floating-point numeric literal
      *> is the algebraic product of the value of its significand and
      *> the quantity derived by raising ten to the power of the
      *> exponent" (§2023:8.3.3.3.3 GR5). 2.0E0 is 2, a value of 1
      *> THRU 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980FF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-LONG VALUE 20.
          88 C VALUE 1 THRU 9 WHEN SET TO FALSE 2.0E0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
