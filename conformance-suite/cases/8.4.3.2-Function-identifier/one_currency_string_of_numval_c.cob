*>--- conformance-case
*> id: one_currency_string_of_numval_c
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.68.3-3, 2014-AR-15.63.2-4, 2002-AR-15.55.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of numval-c-without-argument-2-with-two-currency-strings
*> and the other tests that name it: each function has an argument of the
*> number, class, category and type that its definition asks for
*> (§2023:8.4.3.2.3 SR8). The flagged tests replace the argument in one
*> statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONECURRE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "G"
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "W".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "EUR7".
01 E PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C (X4 "EUR") TO E
    DISPLAY "NUMVAL-C " E
    STOP RUN.
