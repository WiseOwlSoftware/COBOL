      *>--- conformance-case
      *> id: l1c06-currency-non-cobol-equivalent-rebound
      *> rules: [DOC-A.1-43, SR-12.3.7.3-20, SR-13.18.40.3-3,
      *>    2014-SR-12.3.6.2-20, 2014-SR-12.3.6.2-21, 2014-DOC-A.1-40]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Two currency symbols outside the COBOL character repertoire that the
      *> implementor makes equivalent, with two currency strings. ⓐ (U+24D0)
      *> and Ⓐ (U+24B6) are in Annex B of neither 2014 nor 2023, so "any
      *> equivalence between that character and any other character in the
      *> computer's compile-time coded character set is defined by the
      *> implementor" (§2023:12.3.7.3 SR20, §2014:12.3.6.2 SR20). DOC-A.1-43:
      *> two characters outside the repertoire with one invariant upper case
      *> are equivalent. SR21 then refuses them with two currency strings:
      *> "No two CURRENCY SIGN clauses within a single source unit shall
      *> specify equivalent currency symbols unless they specify identical
      *> currency strings". Each clause alone is legal
      *> (l1c06_currency_non_cobol_symbols), and at 2002, which gives them no
      *> equivalence, so are both (pb7765_currency_unpaired_symbols_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "CSM" WITH PICTURE SYMBOL "ⓐ"
           CURRENCY SIGN IS "CCP" WITH PICTURE SYMBOL "Ⓐ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC ⓐ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
