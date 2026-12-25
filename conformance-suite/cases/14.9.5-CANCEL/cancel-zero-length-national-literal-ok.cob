      *>--- conformance-case
      *> id: cancel-zero-length-national-literal-ok
      *> rules: [2014-SR-14.9.5.2-2, SR-14.9.5.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of cancel-zero-length-national-literal: the same
      *> program with the violation removed.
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
           CANCEL N"KZNLX"
           GOBACK.
       END PROGRAM KZNLS.
