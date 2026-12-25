      *>--- conformance-case
      *> id: pb890-value-alphabet-without-through
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23, FMT-13.18.63.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb890-value-alphabet-without-through-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR31 (§2002:13.16.61.2 SR23, §2014:13.18.63.2
      *> SR26): "Alphabet-name-1 may be specified only when the
      *> literals specified in the THROUGH phrase are of class
      *> alphanumeric or national."
      *> The clause has no THROUGH phrase, so there are no such
      *> literals and alphabet-name-1 may not be written. A compiler
      *> that checks the class only when a range is written accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB890A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYALPH IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC X VALUE "Y".
<<         88  CN VALUE "Y" IN MYALPH.
       PROCEDURE DIVISION.
       MAIN-P.
           IF CN DISPLAY "IN".
           STOP RUN.
