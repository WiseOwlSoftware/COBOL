      *>--- conformance-case
      *> id: r85-symbolic-character-beyond-alphabet
      *> rules: [1985-SR-VI.4.5.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-character-beyond-alphabet-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "If the IN phrase is specified, the
      *> ordinal position must exist in the character set named by
      *> alphabet-name-2." The character set of STANDARD-1 has 128
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAHF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
<<         SYMBOLIC CHARACTERS SYM-A IS 129 IN ASC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
