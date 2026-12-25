      *>--- conformance-case
      *> id: c13n2-value-thru-alnum-descending
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-thru-alnum-descending-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR26: "When the THROUGH phrase is specified: a)
      *> when literal-2 is of a class other than alphanumeric or national,
      *> the value of literal-2 shall be less than the value of literal-3.
      *> b) when literal-2 is of class alphanumeric or national, and the
      *> runtime collating sequence is known, the value of literal-2 shall
      *> be less than the value of literal-3." (§2002:13.16.61.2 SR18 and
      *> §2014:13.18.63.2 SR21 say the same.)
      *> This leg (b): alphanumeric literals under an alphabet the program
      *> names (STANDARD-1), so the sequence is known.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C22CF0E4CE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "M".
<<        88 C VALUE "Z" THRU "A" IN A7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
