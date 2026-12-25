      *>--- conformance-case
      *> id: 1985-SR-X_3_1_3-1-control
      *> rules: [1985-SR-X.3.1.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.3.1.3 SR1: "The program-name must conform to the rules
      *> for formation of a user-defined word." The program without the
      *> violation; the control of 1985-SR-X_3_1_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XBC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
