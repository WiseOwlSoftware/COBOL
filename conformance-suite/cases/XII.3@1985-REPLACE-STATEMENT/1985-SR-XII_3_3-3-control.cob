      *>--- conformance-case
      *> id: 1985-SR-XII_3_3-3-control
      *> rules: [1985-SR-XII.3.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." The program without the violation; the control of
      *> 1985-SR-XII_3_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZMC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZQ== BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
