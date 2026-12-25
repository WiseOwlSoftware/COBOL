      *>--- conformance-case
      *> id: r85-alphabet-also-character-again
      *> rules: [1985-SR-VI.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-also-character-again-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "a given character must not be specified
      *> more than once in that clause." The character B is specified
      *> in the ALSO phrase and again by the literal after it. A
      *> compiler that leaves the ALSO phrase out of the comparison
      *> accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "A" ALSO "B", "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
