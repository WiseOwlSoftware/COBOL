      *>--- conformance-case
      *> id: content-entry-second-range-descends
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-second-range-ascends
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR38 (§2002:13.16.61.2 SR28 and
      *> §2014:13.18.63.2 SR31 say the same): "When the THROUGH phrase
      *> is specified: a) when literal-6 is of a class other than
      *> alphanumeric or national, the value of literal-5 shall be less
      *> than the value of literal-6."
      *> The first range of the content-validation entry ascends and
      *> the second descends. Fails if only the first range is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52CRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 Q PIC 99.
<<           88 VALUES 1 THRU 3 9 THRU 7 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
