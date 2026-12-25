      *>--- conformance-case
      *> id: add-1985-second-literal-nonnumeric
      *> rules: [1985-SR-VI.6.6.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-second-literal-nonnumeric-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR2: "Each literal must be a numeric literal."
      *> The second operand before TO is a nonnumeric literal. Fails if
      *> only the first operand of the list is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLIT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 100.
       01  NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD 1 "5" TO N.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
