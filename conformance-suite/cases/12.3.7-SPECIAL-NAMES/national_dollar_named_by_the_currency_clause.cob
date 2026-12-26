*>--- conformance-case
*> id: national_dollar_named_by_the_currency_clause
*> rules: [2014-SR-12.3.6.2-25, SR-12.3.7.3-25]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2014:12.3.6.2 SR25 (§2023:12.3.7.3 SR25): the clause CURRENCY SIGN '$' PICTURE SYMBOL '$' is implied for a
*> source unit that does "not contain a CURRENCY SIGN clause that specifies '$' as the currency symbol (either as
*> literal-7 or literal-8)". Here literal-7, N"$", is the currency symbol, so no clause is implied, and the
*> currency string of the picture is the national $: the item is of usage national, and 1.5 is edited as $1.50.
*> A compiler that implies the alphanumeric clause as well refuses the national item.
IDENTIFICATION DIVISION.
PROGRAM-ID. NDOLL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS N"$".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC $9.99 USAGE NATIONAL.
PROCEDURE DIVISION.
M-P.
    MOVE 1.5 TO E
    IF E = N"$1.50" DISPLAY "EDITED" ELSE DISPLAY "NOT EDITED" END-IF
    STOP RUN.
