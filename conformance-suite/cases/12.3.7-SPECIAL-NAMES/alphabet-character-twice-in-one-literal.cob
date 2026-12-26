      *>--- conformance-case
      *> id: alphabet-character-twice-in-one-literal
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14, 1985-SR-VI.4.5.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: alphabet-literal-with-also-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR14 a (§2014:12.3.6.2 SR14 a,
      *> §2002:12.2.6.2 SR14 a): "A given character shall not be
      *> specified more than once in that ALPHABET clause." The
      *> literal has the character X twice.
      *> Fails if a compiler compares each literal with the ones
      *> before it and not the characters of one literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AL IS "XYX".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
