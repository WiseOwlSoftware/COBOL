      *>--- conformance-case
      *> id: sign-condition-of-literals-only-85
      *> rules: [1985-GR-VI.6.3.1.5-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: sign-condition-of-literals-only-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.5: "Arithmetic-expression-1 must contain at
      *> least one reference to a variable." The expression subtracts
      *> one literal from another. Fails if only a bare literal is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNLITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         IF 5 - 7 IS NEGATIVE DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
