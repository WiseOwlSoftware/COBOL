      *>--- conformance-case
      *> id: 1985-SR-VI_3_3_3-1
      *> rules: [1985-SR-VI.3.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_3_3_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VI.3.3.3 SR1: "The program-name must conform to the
      *> rules for formation of a user-defined word." The program-name
      *> ends with a hyphen.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. R85WAFF-.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
