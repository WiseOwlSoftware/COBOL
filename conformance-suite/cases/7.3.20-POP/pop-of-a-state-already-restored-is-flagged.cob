      *>--- conformance-case
      *> id: pop-of-a-state-already-restored-is-flagged
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: pop_of_each_of_two_saved_states_draws_no_flag
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2: where "the state was restored by a
      *> successful POP directive, the POP directive is unsuccessful and
      *> the implementor shall provide a warning mechanism that the POP
      *> directive was unsuccessful."
      *> One state is saved and the first POP restores it; the marked
      *> POP finds none. In the control,
      *> pop_of_each_of_two_saved_states_draws_no_flag, two are saved,
      *> and the marked line draws no flag.
      *> Fails if a restored state is kept for a second POP directive,
      *> or if the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPTWCF.
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH TURN
       >>POP TURN
<<     >>POP TURN
           DISPLAY "END"
           STOP RUN.
