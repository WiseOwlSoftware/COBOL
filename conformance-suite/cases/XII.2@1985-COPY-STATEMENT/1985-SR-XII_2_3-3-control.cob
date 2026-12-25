      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-3-control
      *> rules: [1985-SR-XII.2.3-3, 2014-SR-7.2.2.2-6]
      *> accept: [85, 2014]
      *> files: [CPY233.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." The program without the violation; the control of
      *> 1985-SR-XII_2_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZCC.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPY233 REPLACING ==ZZQ== BY ==NOWHERE==.
           STOP RUN.
