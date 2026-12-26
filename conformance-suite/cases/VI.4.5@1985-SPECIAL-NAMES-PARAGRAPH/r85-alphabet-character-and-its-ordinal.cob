      *>--- conformance-case
      *> id: r85-alphabet-character-and-its-ordinal
      *> rules: [1985-SR-VI.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-character-and-its-ordinal-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "If the literal phrase of the ALPHABET
      *> clause is specified, a given character must not be specified
      *> more than once in that clause." A is specified by a nonnumeric
      *> literal and again by its ordinal position in the native set.
      *> That position is 66 where the native set begins with the
      *> characters of ASCII and 194 where it is an EBCDIC set, so the
      *> clause writes both. Fails if the literals are compared as they
      *> are written and not by the characters they stand for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AO2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "A", 66, 194.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
