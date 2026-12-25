      *>--- conformance-case
      *> id: r85-replace-pseudo-text-1-semicolon
      *> rules: [1985-SR-XII.3.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-replace-pseudo-text-1-semicolon-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR7: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." Pseudo-text-1 is
      *> a separator semicolon.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZIF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==; == BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
