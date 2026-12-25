      *>--- conformance-case
      *> id: r85-end-program-name-with-a-last-hyphen
      *> rules: [1985-SR-VI.2.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-end-program-name-with-a-last-hyphen-control
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.3 SR1: "The program-name must conform to the
      *> rules for forming a user-defined word." The name in the end
      *> program header ends with a hyphen. It is then no name of a
      *> PROGRAM-ID paragraph either (syntax rule 2), unless that
      *> paragraph breaks its own rule: no header breaks this rule
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WABF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
<<     END PROGRAM R85WABF-.
