      *>--- conformance-case
      *> id: pb5577-content-entry-descending
      *> rules: [SR-13.18.63.3-38, SR-13.18.63.3-36,
      *>    2014-SR-13.18.63.2-31, 2002-SR-13.16.61.2-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-content-entry-descending-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR38: "When the THROUGH phrase is specified: a)
      *> when literal-6 is of a class other than alphanumeric or national,
      *> the value of literal-5 shall be less than the value of literal-6.
      *> b) when literal-5 is of class alphanumeric or national, and the
      *> runtime collating sequence is known, the value of literal-5 shall
      *> be less than the value of literal-6." (§2002:13.16.61.2 SR28 and
      *> §2014:13.18.63.2 SR31 say the same.)
      *> This leg (a): numeric literals of a content-validation entry
      *> descend.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
<<           88 VALUES 50 THRU 1 VALID.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
