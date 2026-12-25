      *>--- conformance-case
      *> id: r85-end-program-name-of-no-program-control
      *> rules: [1985-SR-VI.2.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.3 SR2: "The program-name must be identical to a
      *> program-name declared in a preceding PROGRAM-ID paragraph."
      *> The program without the violation; the control of
      *> r85-end-program-name-of-no-program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WACC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM R85WACC.
