      *>--- conformance-case
      *> id: g2-exit-function-in-program
      *> rules: [2002-SR-14.8.13.2-9, 2014-SR-14.9.13.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite14_exit_function_and_method_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR9 (§2002:14.8.13.2 SR9): "An EXIT FUNCTION
      *> statement may be specified only in a function procedure
      *> division." The marked statement is in a program procedure
      *> division. The control has it in a function procedure
      *> division. Fails if the marked line is accepted in silence.
      *> The statement left the language in 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
<<         EXIT FUNCTION.
           STOP RUN.
