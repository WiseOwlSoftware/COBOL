      *>--- conformance-case
      *> id: second-relation-without-a-variable-85
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: second-relation-without-a-variable-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "The relation condition must contain at least
      *> one reference to a variable." The first relation of the
      *> combined condition refers to N, the second has two literals.
      *> Fails if the compiler looks for a variable in the whole
      *> condition and not in each relation condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N = 1 AND 2 = 2 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
