      *>--- conformance-case
      *> id: display-directive-nonnumeric-operand
      *> rules: [SR-7.3.12.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_display_directives_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR2: "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.3.6, Compile-time arithmetic expressions",
      *> whose operands are numeric literals.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY "AAAA" "BBB"
       >>DISPLAY 2 * 3
<<     >>DISPLAY 1 + "A"
           DISPLAY "DONE"
           STOP RUN.
