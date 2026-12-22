      *>--- conformance-case
      *> id: pb7765-currency-ohm-sign-rebound
      *> rules: [SR-12.3.7.3-20, SR-12.3.7.3-21, 2014-SR-12.3.6.2-20,
      *>    2014-SR-12.3.6.2-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The OHM SIGN (U+2126) and ω with two currency strings. Annex C of 2014
      *> and of 2023 maps (2126,03C9), so they are equivalent currency symbols
      *> and "No two CURRENCY SIGN clauses within a single source unit shall
      *> specify equivalent currency symbols unless they specify identical
      *> currency strings" (§2014:12.3.6.2 SR21, §2023:12.3.7.3 SR21). Annex D
      *> of 2002 has no such pair: pb7765_currency_unpaired_symbols_2002 is
      *> the same pair of clauses, accepted there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "OHM" WITH PICTURE SYMBOL "Ω"
           CURRENCY SIGN IS "OMG" WITH PICTURE SYMBOL "ω".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC ω9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
