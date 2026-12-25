      *>--- conformance-case
      *> id: pb9740_locale_as_a_symbolic_character_85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2: at COBOL-85 LOCALE is no reserved word, so it
      *> may be a symbolic-character, in a later group of the clause
      *> too (kb/Work PB9740). Ordinals 66 to 68 are the letters A to
      *> C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9740D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SA IS 66 LOCALE SB ARE 67 68.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY SA LOCALE SB
           STOP RUN.
