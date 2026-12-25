      *>--- conformance-case
      *> id: use-declarative-performs-nondeclarative
      *> rules: [SR-14.9.49.3-3, 2014-SR-14.9.45.2-3,
      *>     2002-SR-14.8.45.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-declaratives-reference-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR3: "Within a declarative procedure, there
      *> shall be no reference to any nondeclarative procedures except
      *> in a RESUME statement." The marked line breaks it: a
      *> declarative performs a nondeclarative procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USEPN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USEPNF1.dat".
           SELECT F2 ASSIGN TO "C4USEPNF2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1".
       DP1.
<<         PERFORM M-END.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP2.
           PERFORM DP1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
       M-END.
           CONTINUE.
