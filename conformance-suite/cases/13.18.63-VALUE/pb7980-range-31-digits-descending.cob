      *>--- conformance-case
      *> id: pb7980-range-31-digits-descending
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7980-range-31-digits-descending-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR26: "When the THROUGH phrase is specified: a)
      *> when literal-2 is of a class other than alphanumeric or national,
      *> the value of literal-2 shall be less than the value of literal-3.
      *> b) when literal-2 is of class alphanumeric or national, and the
      *> runtime collating sequence is known, the value of literal-2 shall
      *> be less than the value of literal-3." (§2002:13.16.61.2 SR18 and
      *> §2014:13.18.63.2 SR21 say the same.)
      *> This leg (a): numeric literals, literal-2 greater than literal-3
      *> by one in the 31st digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 5.
<<        88 C VALUE
             1234567890123456789012345678902
             THRU 1234567890123456789012345678901.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
