      *>--- conformance-case
      *> id: r85-display-signed-literal
      *> rules: [1985-SR-VI.6.10.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-display-signed-literal-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The literal +15 has a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBOF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
<<         DISPLAY +15.
