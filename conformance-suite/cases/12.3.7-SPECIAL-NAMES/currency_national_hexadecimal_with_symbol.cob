*>--- conformance-case
*> id: currency_national_hexadecimal_with_symbol
*> rules: [SR-12.3.7.3-19, 2014-SR-12.3.6.2-19]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:12.3.7.3 SR19 (§2014:12.3.6.2 SR19): "If literal-7 is an
*> alphanumeric or national literal in hexadecimal format, the PICTURE SYMBOL
*> phrase shall be present in the CURRENCY SIGN clause."
*> Literal-7 is a national hexadecimal literal of one character and the phrase
*> is present, so the clause is legal. The numeric-edited national item E has
*> the currency string, one character, and one digit: its length is 2 and its
*> second character is the digit. The currency character is not shown.
*> Fails if a national hexadecimal literal-7 is refused with the phrase too.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCNHX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS NX"0024" WITH PICTURE SYMBOL "F".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC F9 USAGE NATIONAL.
01 L PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 5 TO E
    COMPUTE L = FUNCTION LENGTH(E)
    DISPLAY "LENGTH " L
    IF E(2:1) = N"5" DISPLAY "DIGIT 5" ELSE DISPLAY "NOT DIGIT 5" END-IF
    STOP RUN.
