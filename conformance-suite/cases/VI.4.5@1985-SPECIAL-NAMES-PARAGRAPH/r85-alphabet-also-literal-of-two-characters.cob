      *>--- conformance-case
      *> id: r85-alphabet-also-literal-of-two-characters
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-also-literal-of-two-characters-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "b. If nonnumeric and associated with a
      *> THROUGH or ALSO phrase, must each be one character in length."
      *> The literal after ALSO has two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WARF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "A" ALSO "BC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
