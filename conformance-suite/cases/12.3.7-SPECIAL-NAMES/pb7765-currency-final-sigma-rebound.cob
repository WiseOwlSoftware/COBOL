      *>--- conformance-case
      *> id: pb7765-currency-final-sigma-rebound
      *> rules: [SR-12.3.7.3-21, 2002-GR-12.2.6.3-13, 2014-SR-12.3.6.2-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Final sigma ς and σ with two currency strings, at the two editions
      *> whose case mapping pairs them: Annex D of 2002 and Annex C of 2014
      *> hold (03C2,03C3). They are one symbol, which may not have two strings
      *> (§2014:12.3.6.2 SR21; at 2002 one symbol by §2002:12.2.6.3 GR13).
      *> The control is pb7765_currency_final_sigma_2023, the same two clauses
      *> at the edition that deleted the mapping.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "FIN" WITH PICTURE SYMBOL "ς"
           CURRENCY SIGN IS "SIG" WITH PICTURE SYMBOL "σ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC σ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
