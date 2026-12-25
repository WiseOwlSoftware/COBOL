      *>--- conformance-case
      *> id: r85-alphabet-duplicate-character-control
      *> rules: [1985-SR-VI.4.5.3-3, 1985-SR-VI.4.5.3-4,
      *>    1985-SR-IV.2.1.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "If the literal phrase of the ALPHABET
      *> clause is specified, a given character must not be specified
      *> more than once in that clause." The program without the
      *> violation; the control of r85-alphabet-duplicate-character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "ABC", "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
