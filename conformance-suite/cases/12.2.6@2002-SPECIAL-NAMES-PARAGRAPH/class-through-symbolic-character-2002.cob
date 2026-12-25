      *>--- conformance-case
      *> id: class-through-symbolic-character-2002
      *> rules: [2002-SR-12.2.6.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR11: "Literal-1, literal-2, literal-3,
      *> literal-4, literal-5, literal-6, and literal-9 shall not
      *> specify a symbolic-character figurative constant."
      *> Literal-6, the operand of THROUGH in the CLASS clause, is the
      *> symbolic-character SA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACTS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SA IS 91
<<         CLASS CZ IS "A" THRU ALL SA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
