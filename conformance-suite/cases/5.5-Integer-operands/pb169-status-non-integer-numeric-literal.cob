      *>--- conformance-case
      *> id: pb169-status-non-integer-numeric-literal
      *> rules: [SR-5.5-2, SR-14.9.42.3-3, 2014-SR-5.5-2,
      *>    2014-SR-14.9.38.2-3, 2002-SR-14.8.38.2-3, 2002-SR-5.4-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb169-status-non-integer-numeric-literal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.42.3 syntax rule 3: "If literal-1 is numeric, it shall be an
      *> integer." The CONDITIONAL is what makes the NON-numeric form legal, and
      *> the same rule bars a numeric one that is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
<<         STOP RUN WITH NORMAL STATUS 0.5.
