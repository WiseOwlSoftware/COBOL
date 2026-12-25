      *>--- conformance-case
      *> id: 1985-SR-XII_3_3-3
      *> rules: [1985-SR-XII.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XII_3_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." Pseudo-text-1 holds a space alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZMF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE == == BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
