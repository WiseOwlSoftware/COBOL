      *>--- conformance-case
      *> id: c13n2-value-thru-numeric-descending
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18, 1985-GR-VI.5.15.5-2]
      *> flag: {kind: syntax, at: {from: 85}, why: "a THRU phrase at a level other than 88, or its two literals, are written in the entry"}
      *> control: c13n2-value-thru-numeric-descending-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3, format 2 and 3: "when literal-2 is of a class
      *> other than alphanumeric or national, the value of literal-2 shall
      *> be less than the value of literal-3". (§1985:VI.5.15.5 GR2:
      *> "Wherever the THRU phrase is used, literal-2 must be less than
      *> literal-3.")
      *> The condition-name has a descending numeric range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2147F743E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 3.
<<        88 C VALUE 5 THRU 2.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "C" ELSE DISPLAY "NOT-C" END-IF
           STOP RUN.
