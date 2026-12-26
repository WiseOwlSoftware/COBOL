      *>--- conformance-case
      *> id: push_with_a_name_saves_no_other_directive
      *> rules: [GR-7.3.22.4-1, GR-7.3.20.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.4 GR1: "If directive-name is specified, the state
      *> of the directive is saved." PUSH TURN saves the state of TURN
      *> alone. POP ALL restores what was "previously stored by a PUSH
      *> directive" (§2023:7.3.20.4 GR3); the state of DEFINE was not,
      *> so V keeps the value of the second DEFINE directive.
      *> Fails if PUSH TURN saves every directive, as PUSH ALL does: V
      *> is 1 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSHONLY.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>PUSH TURN
       >>DEFINE V AS 2 OVERRIDE
           DISPLAY "BETWEEN"
       >>POP ALL
       >>IF V = 2
           DISPLAY "V IS 2"
       >>ELSE
           DISPLAY "V IS 1"
       >>END-IF
           STOP RUN.
