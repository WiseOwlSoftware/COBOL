      *>--- conformance-case
      *> id: const-compilation-variable-operand
      *> rules: [2002-SR-13.9.2-7, 2014-SR-13.10.2-7, SR-13.10.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: const-compilation-variable-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR7 (§2002:13.9.2 SR7): none of the operands of the
      *> arithmetic expression of a constant entry shall be a
      *> compilation-variable-name. Fails if the line is accepted in silence.
       >>DEFINE CV1 AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNCVOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT AS CV1 + 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
