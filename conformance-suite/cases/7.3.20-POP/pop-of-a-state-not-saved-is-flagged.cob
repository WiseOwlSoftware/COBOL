      *>--- conformance-case
      *> id: pop-of-a-state-not-saved-is-flagged
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: pop_of_a_state_saved_draws_no_flag
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2: where the state of the directive "was not
      *> saved by a previously successfully executed PUSH directive in
      *> this compilation group", the POP directive is unsuccessful
      *> "and the implementor shall provide a warning mechanism that
      *> the POP directive was unsuccessful."
      *> No PUSH directive stands before the marked one. The control,
      *> pop_of_a_state_saved_draws_no_flag, is the same program with
      *> the state saved first: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked
      *> line that it does not report for the control, or refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPNSVF.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>POP TURN
           DISPLAY "END"
           STOP RUN.
