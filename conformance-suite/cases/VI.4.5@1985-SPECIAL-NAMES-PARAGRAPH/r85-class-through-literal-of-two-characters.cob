      *>--- conformance-case
      *> id: r85-class-through-literal-of-two-characters
      *> rules: [1985-SR-VI.4.5.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_4_5_3-11-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11: "b. If nonnumeric and associated with a
      *> THROUGH phrase, must each be one character in length."
      *> The literal after THROUGH has two characters;
      *> 1985-SR-VI_4_5_3-11 has the one before it. A compiler that
      *> checks the first literal only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CTT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CLS-1 IS "A" THROUGH "BC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
