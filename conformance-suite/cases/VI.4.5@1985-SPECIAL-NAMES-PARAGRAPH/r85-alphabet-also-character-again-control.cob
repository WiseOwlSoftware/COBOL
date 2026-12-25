      *>--- conformance-case
      *> id: r85-alphabet-also-character-again-control
      *> rules: [1985-SR-VI.4.5.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "a given character must not be specified
      *> more than once in that clause." The control of
      *> r85-alphabet-also-character-again: the literal after the ALSO
      *> phrase specifies another character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "A" ALSO "B", "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
