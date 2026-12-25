*>--- conformance-case
*> id: currency-symbol-twice-control
*> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21, 2002-SR-12.2.6.2-22]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of currency-symbol-twice: the second clause has another symbol.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12CSTC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
    CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "G".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
