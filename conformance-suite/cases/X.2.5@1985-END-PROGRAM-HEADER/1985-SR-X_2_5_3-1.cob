      *>--- conformance-case
      *> id: 1985-SR-X_2_5_3-1
      *> rules: [1985-SR-X.2.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_2_5_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:X.2.5.3 SR1: "The program-name must conform to the rules
      *> for forming a user-defined word." The name in the end program
      *> header ends with a hyphen. It is then no name of a PROGRAM-ID
      *> paragraph either (syntax rule 2), unless that paragraph breaks
      *> its own rule: no header breaks this rule alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XAF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
<<     END PROGRAM R85XAF-.
