      *>--- conformance-case
      *> id: display-later-literal-signed-85
      *> rules: [1985-SR-VI.6.10.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: display-later-literal-signed-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The first operand of the marked statement
      *> is a nonnumeric literal, the second a numeric one with a sign.
      *> Fails if only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPLS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
<<         DISPLAY "A" -15.
