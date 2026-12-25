      *>--- conformance-case
      *> id: 1985-SR-VI_4_5_3-11
      *> rules: [1985-SR-VI.4.5.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_4_5_3-11-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11: "b. If nonnumeric and associated with a
      *> THROUGH phrase, must each be one character in length." The
      *> rule is of the literals of the literal-4 phrase. The first
      *> literal of the THROUGH phrase has two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WALF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CLS-1 IS "AB" THROUGH "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
