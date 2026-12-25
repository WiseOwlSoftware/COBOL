      *>--- conformance-case
      *> id: pop_of_each_of_two_saved_states_draws_no_flag
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2 calls a POP directive unsuccessful where no
      *> state is left that a PUSH directive saved. Here two states are
      *> saved and each POP directive restores one.
      *> The control of pop-of-a-state-already-restored-is-flagged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPTWCC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH TURN
       >>PUSH TURN
       >>POP TURN
<<     >>POP TURN
           DISPLAY "END"
           STOP RUN.
