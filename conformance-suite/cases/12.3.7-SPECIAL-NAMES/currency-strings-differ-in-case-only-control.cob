*>--- conformance-case
*> id: currency-strings-differ-in-case-only-control
*> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of currency-strings-differ-in-case-only: the third clause has a
*> symbol of its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCSCC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "G"
    CURRENCY SIGN IS "eur" WITH PICTURE SYMBOL "W".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
