      *>--- conformance-case
      *> id: r85-alphabet-through-symbolic-character
      *> rules: [1985-SR-VI.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-through-symbolic-character-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR5: "Literal-1, literal-2, literal-3,
      *> literal-4, and literal-5 must not specify a symbolic-character
      *> figurative constant." Literal-2, after THROUGH, is the
      *> symbolic-character SYM-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WATF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "X" THROUGH SYM-A
           SYMBOLIC CHARACTERS SYM-A IS 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
