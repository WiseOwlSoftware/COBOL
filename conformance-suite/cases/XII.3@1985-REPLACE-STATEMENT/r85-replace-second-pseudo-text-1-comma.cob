      *>--- conformance-case
      *> id: r85-replace-second-pseudo-text-1-comma
      *> rules: [1985-SR-XII.3.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-replace-second-pseudo-text-1-comma-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR7: "Pseudo-text-1 must not consist entirely
      *> of a separator comma or a separator semicolon." The
      *> pseudo-text-1 of the first pair complies, that of the second
      *> pair is a separator comma alone. Fails if a compiler checks
      *> only the first pair of the REPLACE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607RPF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==QA== BY ==QB== ==, == BY ==QC==.
           DISPLAY "DONE".
           STOP RUN.
