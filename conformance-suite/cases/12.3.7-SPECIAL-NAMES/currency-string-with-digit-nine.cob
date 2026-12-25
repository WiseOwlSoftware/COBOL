*>--- conformance-case
*> id: currency-string-with-digit-nine
*> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
*>    2002-SR-12.2.6.2-20]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_currency_string_with_symbol
*> source-format: free
*>---
*> §2023:12.3.7.3 SR23 b (§2014:12.3.6.2 SR23 and §2002:12.2.6.2 SR20 the same): with the PICTURE SYMBOL phrase literal-7
*> "may consist of any characters from the computer's coded character set except for the digits 0 through 9" and five others.
*> The currency string has the digit 9 before a letter.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSSDIGITB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "9E" PICTURE SYMBOL "U". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
