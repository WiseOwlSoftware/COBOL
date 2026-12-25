      *>--- conformance-case
      *> id: r85-end-program-name-of-no-program
      *> rules: [1985-SR-VI.2.4.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-end-program-name-of-no-program-control
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.3 SR2: "The program-name must be identical to a
      *> program-name declared in a preceding PROGRAM-ID paragraph." No
      *> PROGRAM-ID paragraph declares the name in the end program
      *> header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WACF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
<<     END PROGRAM R85OTHER.
