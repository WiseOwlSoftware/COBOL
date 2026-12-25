      *>--- conformance-case
      *> id: suite23-push-flag-14-inside-a-statement
      *> rules: [SR-7.3.22.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_flag_14_before_a_statement
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR2: "If directive-name is specified, the PUSH
      *> directive shall not be specified where directive-name must not
      *> be specified." §2023:7.3.15.3 SR1: "The FLAG-14 directive may
      *> be specified only between clauses in divisions other than the
      *> procedure division and only between statements in the procedure
      *> division."
      *> The marked directive stands between two operands of a DISPLAY
      *> statement.
      *> Fails if only the directives that may not stand within a
      *> compilation unit are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PF14.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "C"
<<     >>PUSH FLAG-14
               "D"
           STOP RUN.
