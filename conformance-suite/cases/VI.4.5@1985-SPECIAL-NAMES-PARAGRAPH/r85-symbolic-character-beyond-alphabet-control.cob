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
      *> SYM-B is the last position: the set of STANDARD-1, the American
      *> National Standard X3.4-1977 (§1985:VI.4.5.4 GR4a), is a 7-bit
      *> code of 128 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAHC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
           SYMBOLIC CHARACTERS SYM-A IS 66 IN ASC
           SYMBOLIC CHARACTERS SYM-B IS 128 IN ASC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
