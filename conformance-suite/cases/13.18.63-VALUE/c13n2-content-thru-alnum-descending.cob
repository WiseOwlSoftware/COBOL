      *>--- conformance-case
      *> id: c13n2-content-thru-alnum-descending
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: c13n2-content-thru-alnum-descending-ok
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
      *> This leg (b): alphanumeric literals under an alphabet the program
      *> names (STANDARD-1) descend.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C23C5C4545.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC X.
<<           88 VALUES "Z" THRU "A" IN A7 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
