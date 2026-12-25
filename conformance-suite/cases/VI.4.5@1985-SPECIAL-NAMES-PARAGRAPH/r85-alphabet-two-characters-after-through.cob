      *>--- conformance-case
      *> id: r85-alphabet-two-characters-after-through
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-through-literal-of-two-characters-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "b. If nonnumeric and associated with a
      *> THROUGH or ALSO phrase, must each be one character in length."
      *> The literal after THROUGH has two characters;
      *> r85-alphabet-through-literal-of-two-characters has the one
      *> before it. A compiler that checks the first literal only
      *> accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "B" THRU "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
