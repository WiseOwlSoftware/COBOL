      *>--- conformance-case
      *> id: 1985-SR-X_2_5_3-1-control
      *> rules: [1985-SR-X.2.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.2.5.3 SR1: "The program-name must conform to the rules
      *> for forming a user-defined word." The program without the
      *> violation; the control of 1985-SR-X_2_5_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XAC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM R85XAC.
