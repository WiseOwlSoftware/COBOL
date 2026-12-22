      *>--- conformance-case
      *> id: pb7765-currency-circled-letter-case-partner
      *> rules: [SR-13.18.40.3-2, SR-13.18.40.3-3, 2002-SR-13.16.38.2-2, 2002-SR-13.16.38.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> CURRENCY SIGN IS "ⓐ" (U+24D0) with a PICTURE that writes Ⓐ (U+24B6).
      *> Neither character is in the COBOL character repertoire of COBOL-85 or
      *> COBOL 2002, and neither edition gives such a character an equivalent:
      *> 2002 folds letters only, and a letter is "A basic letter or an
      *> extended letter" (§2002:4); 1985 says "All other lowercase letters
      *> are not equivalent to their corresponding uppercase representations"
      *> (§1985:VI.5.9.3 SR3). So Ⓐ is neither the currency symbol nor a
      *> picture symbol. From 2014 the equivalence is the implementor's
      *> (§2014:12.3.6.2 SR20, DOC-A.1-43) and l1c06_currency_non_cobol_symbols
      *> writes the pair. The symbol as given is accepted at 2002 in
      *> pb7765_currency_unpaired_symbols_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "ⓐ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC Ⓐ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
