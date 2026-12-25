      *>--- conformance-case
      *> id: call-zero-length-national-literal-ok
      *> rules: [2014-SR-14.9.4.2-2, SR-14.9.4.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of call-zero-length-national-literal: the same
      *> program with the violation removed.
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
           CALL N"CZNLX"
           GOBACK.
       END PROGRAM CZNLS.
