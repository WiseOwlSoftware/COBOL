      *>--- conformance-case
      *> id: 1985-SR-VI_6_25_3-2
      *> rules: [1985-SR-VI.6.25.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_25_3-2-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.3 SR2: "All literals must be described as
      *> nonnumeric literals, and all identifiers, except identifier-4,
      *> must be described implicitly or explicitly as USAGE IS
      *> DISPLAY."
      *> Literal-1 is a numeric literal. In the control it is
      *> nonnumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         STRING 5 DELIMITED BY SIZE INTO R.
           DISPLAY R.
           STOP RUN.
