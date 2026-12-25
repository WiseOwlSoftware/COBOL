      *>--- conformance-case
      *> id: r85-alphabet-character-within-range-again-control
      *> rules: [1985-SR-VI.4.5.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "a given character must not be specified
      *> more than once in that clause." The control of
      *> r85-alphabet-character-within-range-again: the literal after
      *> the range specifies a character outside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS 1 THRU 5, 6.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
