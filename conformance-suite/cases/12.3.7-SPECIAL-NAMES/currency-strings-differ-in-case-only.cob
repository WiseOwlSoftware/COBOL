*>--- conformance-case
*> id: currency-strings-differ-in-case-only
*> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: currency-strings-differ-in-case-only-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR21 (§2014:12.3.6.2 SR21): "No two CURRENCY SIGN clauses
*> within a single source unit shall specify equivalent currency symbols
*> unless they specify identical currency strings."
*> The first and the third clause give the symbol U the strings EUR and eur.
*> The letters of a literal are treated in a case-sensitive manner
*> (§2023:8.1.3.2 GR3 a), §2014:8.1.2.1 GR3 a)), so the strings are not
*> identical. The second clause stands between the two.
*> Accepted by a compiler that folds the case of the strings, as it does that
*> of the symbols, or that compares a clause only with the one before it.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCSC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "G"
    CURRENCY SIGN IS "eur" WITH PICTURE SYMBOL "U". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
