      *>--- conformance-case
      *> id: r85-display-signed-literal-control
      *> rules: [1985-SR-VI.6.10.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The program without the violation; the
      *> control of r85-display-signed-literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBOC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
           DISPLAY 15.
