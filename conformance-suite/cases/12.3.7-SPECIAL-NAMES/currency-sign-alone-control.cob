*>--- conformance-case
*> id: currency-sign-alone-control
*> rules: [SR-12.3.7.3-22, 2014-SR-12.3.6.2-22, 2002-SR-12.2.6.2-19,
*>    2014-SR-12.3.6.2-19, SR-12.3.7.3-19]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of the tests of a refused literal-7 without the PICTURE SYMBOL phrase: the one character # is the currency string
*> and the currency symbol.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12CACT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "#".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC #9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 5 TO E
    DISPLAY E
    STOP RUN.
