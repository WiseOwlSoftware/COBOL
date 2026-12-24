      *>--- conformance-case
      *> id: alphabet_of_an_undefined_locale_name
      *> rules: [2002-SR-12.2.6.2-21]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR21: the locale-name of the LOCALE phrase
      *> of an ALPHABET clause is one that a LOCALE clause defines.
      *> No LOCALE clause defines NOWHERE, so the paragraph is
      *> illegal. The accepted form needs a LOCALE clause, whose
      *> external name or literal is the implementor's
      *> (§2002:12.2.6.3 GR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPNOLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS LOCALE NOWHERE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A"
           STOP RUN.
