      *>--- conformance-case
      *> id: 1985-SR-VI_4_5_3-7
      *> rules: [1985-SR-VI.4.5.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_4_5_3-7-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR7: "The same symbolic-character-1 must appear
      *> only once in a SYMBOLIC CHARACTERS clause." SYM-A appears
      *> twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAXF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A SYM-A ARE 66 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
