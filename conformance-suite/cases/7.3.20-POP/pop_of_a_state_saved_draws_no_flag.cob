      *>--- conformance-case
      *> id: pop_of_a_state_saved_draws_no_flag
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2 calls a POP directive unsuccessful where
      *> the state "was not saved by a previously successfully
      *> executed PUSH directive in this compilation group". Here the
      *> state was saved, so the directive is successful.
      *> The control of pop-of-a-state-not-saved-is-flagged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPSVDC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH TURN
<<     >>POP TURN
           DISPLAY "END"
           STOP RUN.
