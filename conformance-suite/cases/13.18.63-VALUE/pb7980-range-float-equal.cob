      *>--- conformance-case
      *> id: pb7980-range-float-equal
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>     2002-SR-13.16.61.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A range of one value in two notations. "when
      *> literal-2 is of a class other than alphanumeric or national,
      *> the value of literal-2 shall be less than the value of
      *> literal-3" (§2002:13.16.61.2 SR18 a), §2014:13.18.63.2 SR21
      *> a), §2023:13.18.63.3 SR26 a)). "The value of a floating-point
      *> numeric literal is the algebraic product of the value of its
      *> significand and the quantity derived by raising ten to the
      *> power of the exponent" (§2023:8.3.3.3.3 GR5). 5.0E1 is 50,
      *> which is not less than 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980RE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-LONG VALUE 20.
          88 C VALUE 5.0E1 THRU 50.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
