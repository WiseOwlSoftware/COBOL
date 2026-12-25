      *>--- conformance-case
      *> id: 1985-SR-VI_6_10_3-2
      *> rules: [1985-SR-VI.6.10.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_10_3-2-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The literal 1.5 is no integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBNF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
<<         DISPLAY 1.5.
