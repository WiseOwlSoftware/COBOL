      *>--- conformance-case
      *> id: g85_f07_02
      *> rules: [1985-SR-VI.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85_f07_02-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR5: "Literal-1, literal-2, literal-3,
      *> literal-4, and literal-5 must not specify a symbolic-character
      *> figurative constant." Literal-4 of the CLASS clause is the
      *> symbolic-character SYM-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAVF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A IS 66
<<         CLASS CLS-1 IS SYM-A "X".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
