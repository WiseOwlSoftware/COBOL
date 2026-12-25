      *>--- conformance-case
      *> id: replace-second-pseudo-text-1-without-a-text-word
      *> rules: [1985-SR-XII.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: replace-second-pseudo-text-1-without-a-text-word-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." The first pair is right; pseudo-text-1 of the
      *> second, on the marked line, holds a space alone. A compiler
      *> that checks the first pair alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZM2.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZQ== BY ==NOWHERE==
<<                 == == BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
