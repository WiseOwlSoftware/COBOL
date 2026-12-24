      *>--- conformance-case
      *> id: suite23-push-all-inside-a-statement
      *> rules: [SR-7.3.22.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_all_and_pop_all_between_statements
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR3: "If ALL is specified, the PUSH directive
      *> shall be specified only in a compilation unit between clauses
      *> in divisions other than the procedure division and between
      *> statements in the procedure division."
      *> The marked directive stands between two operands of a DISPLAY
      *> statement.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPALL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
<<     >>PUSH ALL
               "B"
       >>POP ALL
           DISPLAY "C"
           STOP RUN.
       END PROGRAM PPALL.
