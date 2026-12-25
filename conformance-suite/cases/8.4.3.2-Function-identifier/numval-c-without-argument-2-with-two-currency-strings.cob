*>--- conformance-case
*> id: numval-c-without-argument-2-with-two-currency-strings
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.68.3-3, 2014-AR-15.63.2-4, 2002-AR-15.55.2-4]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: one_currency_string_of_numval_c
*> source-format: free
*>---
*> NUMVAL-C has an argument-2 or the word LOCALE where the compilation
*> unit has more than one currency string; this one has two
*> (§2023:15.68.3 AR3, §2023:8.4.3.2.3 SR8). The control has the same
*> program with an argument that the function takes.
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
    MOVE FUNCTION NUMVAL-C (X4) TO E *> <<
    DISPLAY "NUMVAL-C " E
    STOP RUN.
