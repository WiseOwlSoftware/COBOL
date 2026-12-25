      *>--- conformance-case
      *> id: cancel-zero-length-national-literal
      *> rules: [2014-SR-14.9.5.2-2, SR-14.9.5.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: cancel-zero-length-national-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR2 (§2014:14.9.5.2 SR2): "Literal-1 shall be
      *> an alphanumeric or national literal and shall not be a
      *> zero-length literal." The literal is national and has no
      *> characters. The program that has it is not called. Fails if
      *> the check of the length looks only at alphanumeric literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KZNLM.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM KZNLM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KZNLS.
       PROCEDURE DIVISION.
       P1.
<<         CANCEL N""
           GOBACK.
       END PROGRAM KZNLS.
