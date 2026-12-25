      *>--- conformance-case
      *> id: r85-alphabet-character-within-range-again
      *> rules: [1985-SR-VI.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-character-within-range-again-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "a given character must not be specified
      *> more than once in that clause." The range 1 THRU 5 specifies
      *> the character at the ordinal position 3 (§1985:VI.4.5.4 GR4d
      *> 5), and the literal 3 specifies it again. Ordinal positions,
      *> so that no native character set decides which characters the
      *> range holds. A compiler that compares only the literals as
      *> written accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS 1 THRU 5, 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
