      *>--- conformance-case
      *> id: push_turn_inside_a_statement
      *> rules: [SR-7.3.22.3-2, SR-7.3.20.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR2: "If directive-name is specified, the PUSH
      *> directive shall not be specified where directive-name must not
      *> be specified." §2023:7.3.25.4 GR5, "If specified within a
      *> statement, the TURN directive does not apply to any phrase of
      *> that statement", lets a TURN directive stand there, so PUSH
      *> TURN may too, and POP TURN by §2023:7.3.20.3 SR2. Both stand
      *> among the operands of one DISPLAY statement.
      *> Fails if every PUSH or POP with a directive-name is refused
      *> inside a statement, or ends the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSHTURN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "C"
       >>PUSH TURN
               "D"
       >>POP TURN
               "E"
           STOP RUN.
