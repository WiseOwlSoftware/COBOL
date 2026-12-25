      *>--- conformance-case
      *> id: r85-end-program-name-with-a-last-hyphen-control
      *> rules: [1985-SR-VI.2.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.3 SR1: "The program-name must conform to the
      *> rules for forming a user-defined word." The program without
      *> the violation; the control of
      *> r85-end-program-name-with-a-last-hyphen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WABC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM R85WABC.
