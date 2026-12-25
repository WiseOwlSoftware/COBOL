      *>--- conformance-case
      *> id: r85-symbolic-character-beyond-alphabet-control
      *> rules: [1985-SR-VI.4.5.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "If the IN phrase is specified, the
      *> ordinal position must exist in the character set named by
      *> alphabet-name-2." The program without the violation; the
      *> control of r85-symbolic-character-beyond-alphabet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAHC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
           SYMBOLIC CHARACTERS SYM-A IS 66 IN ASC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
