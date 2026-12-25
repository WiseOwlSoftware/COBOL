      *>--- conformance-case
      *> id: r85-alphabet-two-characters-before-also
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-also-literal-of-two-characters-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "b. If nonnumeric and associated with a
      *> THROUGH or ALSO phrase, must each be one character in length."
      *> The literal before ALSO has two characters.
      *> Fails if only the literals after ALSO are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "AC" ALSO "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
