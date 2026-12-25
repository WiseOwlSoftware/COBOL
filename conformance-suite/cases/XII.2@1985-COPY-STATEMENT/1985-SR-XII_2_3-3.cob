      *>--- conformance-case
      *> id: 1985-SR-XII_2_3-3
      *> rules: [1985-SR-XII.2.3-3, 2014-SR-7.2.2.2-6]
      *> flag: {kind: syntax, at: [85, 2014]}
      *> control: 1985-SR-XII_2_3-3-control
      *> files: [CPY233.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." Pseudo-text-1 holds a space alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZCF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPY233 REPLACING == == BY ==NOWHERE==.
           STOP RUN.
