      *>--- conformance-case
      *> id: g85_f07_01
      *> rules: [1985-SR-VI.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85_f07_01-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR5: "Literal-1, literal-2, literal-3,
      *> literal-4, and literal-5 must not specify a symbolic-character
      *> figurative constant." Literal-1 of the ALPHABET clause is the
      *> symbolic-character SYM-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WASF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS SYM-A "X" "Y"
           SYMBOLIC CHARACTERS SYM-A IS 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
