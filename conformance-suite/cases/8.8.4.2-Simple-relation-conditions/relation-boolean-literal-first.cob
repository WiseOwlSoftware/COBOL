      *>--- conformance-case
      *> id: relation-boolean-literal-first
      *> rules: [2002-SR-8.8.4.1.1.2-3, 2014-SR-8.8.4.1.1.2-3,
      *>    SR-8.8.4.2.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: relation-boolean-literal-first-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR3 (§2002:8.8.4.1.1.2 SR3, §2014:8.8.4.1.1.2
      *> SR3): in format 1 of the relation condition "All literals
      *> shall be of class alphanumeric, national, or numeric." The
      *> literal of the marked relation is its first operand and of
      *> class boolean; X1 is of class alphanumeric, so the relation
      *> is of format 1. Fails if only the literal of the second
      *> operand is held to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBOOL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF B"1" = X1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
