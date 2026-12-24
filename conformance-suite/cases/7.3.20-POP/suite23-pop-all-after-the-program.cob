      *>--- conformance-case
      *> id: suite23-pop-all-after-the-program
      *> rules: [SR-7.3.20.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_all_and_pop_all_between_statements
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR3: "If ALL is specified, the POP directive
      *> shall be specified only in a compilation unit, between clauses
      *> in divisions other than the procedure division, and between
      *> statements in the procedure division."
      *> The marked directive stands after the last compilation unit; a
      *> PUSH directive has saved a state for it.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPALL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH ALL
           DISPLAY "B"
           DISPLAY "C"
           STOP RUN.
       END PROGRAM PPALL.
<<     >>POP ALL
