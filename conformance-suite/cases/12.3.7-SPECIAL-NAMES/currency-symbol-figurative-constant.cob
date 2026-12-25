*>--- conformance-case
*> id: currency-symbol-figurative-constant
*> rules: [SR-12.3.7.3-26, 2014-SR-12.3.6.2-26, 2002-SR-12.2.6.2-22]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_currency_string_with_symbol
*> source-format: free
*>---
*> §2023:12.3.7.3 SR26 (§2014:12.3.6.2 SR26 the same): literal-8 "shall be neither a figurative constant nor a hexadecimal
*> literal"; §2002:12.2.6.2 SR22: "It shall not be a figurative constant."
*> Literal-8 is the figurative constant ALL "#", whose character SR27 permits.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12CSFC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL ALL "#". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
