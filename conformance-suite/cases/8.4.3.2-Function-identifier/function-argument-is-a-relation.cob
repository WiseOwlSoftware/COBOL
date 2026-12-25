      *>--- conformance-case
      *> id: function-argument-is-a-relation
      *> rules: [SR-8.4.3.2.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: function_argument_is_a_relation_control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a
      *> literal, a boolean expression, or an arithmetic expression."
      *> The argument of the marked line is a relation condition.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FCNDA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION FCNDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCNDA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FCNDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) VALUE 12.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE E = FUNCTION FCNDA (A > 3)
           DISPLAY E
           STOP RUN.
       END PROGRAM PCNDA.
