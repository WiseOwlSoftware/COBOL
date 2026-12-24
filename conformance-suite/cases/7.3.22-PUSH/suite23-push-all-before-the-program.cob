      *>--- conformance-case
      *> id: suite23-push-all-before-the-program
      *> rules: [SR-7.3.22.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_all_and_pop_all_between_statements
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR3: "If ALL is specified, the PUSH directive
      *> shall be specified only in a compilation unit between clauses
      *> in divisions other than the procedure division and between
      *> statements in the procedure division."
      *> The marked directive stands before the first compilation unit.
      *> Fails if the line is accepted in silence.
<<     >>PUSH ALL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPALL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
           DISPLAY "B"
       >>POP ALL
           DISPLAY "C"
           STOP RUN.
       END PROGRAM PPALL.
