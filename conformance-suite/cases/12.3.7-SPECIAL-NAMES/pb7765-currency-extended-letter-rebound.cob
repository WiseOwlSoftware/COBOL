      *>--- conformance-case
      *> id: pb7765-currency-extended-letter-rebound
      *> rules: [SR-12.3.7.3-21, 2002-GR-12.2.6.3-13, 2014-SR-12.3.6.2-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Two CURRENCY SIGN clauses whose symbols are é and É, with two
      *> different currency strings. Both are extended letters and each
      *> edition's case mapping holds (00C9,00E9), so they are one symbol
      *> (pb7765_currency_extended_letter_case has the derivation), and "No
      *> two CURRENCY SIGN clauses within a single source unit shall specify
      *> equivalent currency symbols unless they specify identical currency
      *> strings" (§2023:12.3.7.3 SR21, §2014:12.3.6.2 SR21). At 2002 the
      *> lowercase é "is treated as its uppercase equivalent" (§2002:12.2.6.3
      *> GR13), which gives the symbol É two currency strings.
      *> The control is pb7765_currency_extended_letter_case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "É".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC é9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
