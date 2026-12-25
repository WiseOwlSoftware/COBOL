      *>--- conformance-case
      *> id: 1985-SR-VI_6_10_3-2-control
      *> rules: [1985-SR-VI.6.10.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be
      *> an unsigned integer." The program without the violation; the
      *> control of 1985-SR-VI_6_10_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBNC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
           DISPLAY 15.
