      *>--- conformance-case
      *> id: obsolete-2023-literal-continuation
      *> rules: [SR-6.3.5-1]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-literal-continuation-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 SR1: "continuation of literals using the fixed
      *> continuation indicator is an obsolete feature." The literal
      *> runs to the end of the program-text area, column 72; the
      *> marked line has the indicator.
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY                                                   "AB
<<    -    "CD".
           STOP RUN.
