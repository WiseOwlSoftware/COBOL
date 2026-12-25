      *>--- conformance-case
      *> id: r85-alphabet-through-symbolic-character-control
      *> rules: [1985-SR-VI.4.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR5: "Literal-1, literal-2, literal-3,
      *> literal-4, and literal-5 must not specify a symbolic-character
      *> figurative constant." The program without the violation; the
      *> control of r85-alphabet-through-symbolic-character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WATC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "X" THROUGH "Z"
           SYMBOLIC CHARACTERS SYM-A IS 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
