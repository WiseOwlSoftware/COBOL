      *>--- conformance-case
      *> id: call-zero-length-national-literal
      *> rules: [2014-SR-14.9.4.2-2, SR-14.9.4.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: call-zero-length-national-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR2 (§2014:14.9.4.2 SR2): "Literal-1 shall be
      *> an alphanumeric or national literal and shall not be a
      *> zero-length literal." The literal is national and has no
      *> characters. The program that has it is not called. Fails if
      *> the check of the length looks only at alphanumeric literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CZNLM.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM CZNLM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CZNLS.
       PROCEDURE DIVISION.
       P1.
<<         CALL N""
           GOBACK.
       END PROGRAM CZNLS.
