      *>--- conformance-case
      *> id: alphabet-character-and-its-ordinal
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabet-literals-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR14 a: "A given character shall not be
      *> specified more than once in that ALPHABET clause." The same
      *> sentence stands in §2014:12.3.6.2 and §2002:12.2.6.2.
      *> "A" is specified by a literal and again by its ordinal position
      *> in the native set. That position is 66 where the native set
      *> begins with the characters of ISO/IEC 646 and 194 where it is
      *> an EBCDIC set, so the clause writes both. Fails if the
      *> literals are compared as they are written and not by the
      *> characters they stand for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALCHORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AL IS "A" 66 194.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
