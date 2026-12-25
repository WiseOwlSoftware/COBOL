      *>--- conformance-case
      *> id: r85-alphabet-through-literal-of-two-characters-control
      *> rules: [1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "b. If nonnumeric and associated with a
      *> THROUGH or ALSO phrase, must each be one character in length."
      *> The program without the violation; the control of
      *> r85-alphabet-through-literal-of-two-characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAQC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "B" THRU "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
