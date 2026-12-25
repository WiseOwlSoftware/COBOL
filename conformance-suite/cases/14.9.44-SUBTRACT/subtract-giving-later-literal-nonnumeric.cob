      *>--- conformance-case
      *> id: subtract-giving-later-literal-nonnumeric
      *> rules: [SR-14.9.44.3-3, 2014-SR-14.9.40.2-3,
      *>    2002-SR-14.8.40.2-3, 1985-SR-VI.6.26.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-refusal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR3: "Literal-1 and literal-2 shall be numeric
      *> literals." The marked line is of format 2 (GIVING). Its first
      *> literal-1 is numeric and the second is alphanumeric. Fails if
      *> the first subtrahend of that format alone is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLIT2G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT 1 12 FROM 20 GIVING R.
<<         SUBTRACT 1 "12" FROM 20 GIVING R.
           STOP RUN.
