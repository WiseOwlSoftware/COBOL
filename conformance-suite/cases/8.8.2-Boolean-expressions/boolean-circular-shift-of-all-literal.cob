      *>--- conformance-case
      *> id: boolean-circular-shift-of-all-literal
      *> rules: [SR-8.8.2-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR5: "The first operand in a boolean shift
      *> operation shall not be the figurative constant ALL literal."
      *> The operation is a circular shift, B-SHIFT-RC.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that asks at B-SHIFT-L alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103SRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE BR = ALL B"01" B-SHIFT-RC 1
           DISPLAY "END"
           STOP RUN.
