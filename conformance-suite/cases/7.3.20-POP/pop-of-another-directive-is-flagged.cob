      *>--- conformance-case
      *> id: pop-of-another-directive-is-flagged
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: pop_of_a_state_saved_draws_no_flag
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2: where the state of the directive "was not
      *> saved by a previously successfully executed PUSH directive in
      *> this compilation group", the POP directive is unsuccessful "and
      *> the implementor shall provide a warning mechanism that the POP
      *> directive was unsuccessful."
      *> The PUSH directive saves the state of DEFINE, and the marked
      *> line names TURN. The control is the same program with PUSH
      *> TURN.
      *> Fails if the marked line draws no flag: a compiler with one
      *> count of the PUSH directives for all directive-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103PPO.
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH DEFINE
<<     >>POP TURN
           DISPLAY "END"
           STOP RUN.
