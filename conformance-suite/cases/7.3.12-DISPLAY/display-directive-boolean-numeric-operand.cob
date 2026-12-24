      *>--- conformance-case
      *> id: display-directive-boolean-numeric-operand
      *> rules: [SR-7.3.12.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-7_3_12_3-3
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR3: "Boolean-expression-1 shall be formed in
      *> accordance with 7.3.7, Compile-time boolean expressions", which
      *> allows boolean literals alone. One operand on the marked line
      *> is numeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DISPLAY B"1" B-AND 0
           DISPLAY "DONE"
           STOP RUN.
