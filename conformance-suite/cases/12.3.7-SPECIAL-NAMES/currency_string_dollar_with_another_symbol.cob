      *>--- conformance-case
      *> id: currency_string_dollar_with_another_symbol
      *> rules: [SR-12.3.7.3-25, 2014-SR-12.3.6.2-25]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR25, §2014:12.3.6.2 SR25: "If a source unit
      *> does not contain a CURRENCY SIGN clause that specifies '$' as
      *> the currency symbol (either as literal-7 or literal-8), the
      *> clause CURRENCY SIGN '$' PICTURE SYMBOL '$' is implied for that
      *> source unit."
      *> The clause has $ as its currency string and U as its currency
      *> symbol, so $ is not specified as the symbol and the clause for
      *> $ is implied: both pictures are valid and print $.
      *> Fails if a clause with $ as its string suppresses the implied
      *> clause; the PICTURE with $ is refused then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURDOLU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC $9.99.
       01 F PIC U9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO E
           MOVE 2.5 TO F
           DISPLAY E " " F
           STOP RUN.
