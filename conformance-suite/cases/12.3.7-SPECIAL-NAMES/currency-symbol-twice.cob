*>--- conformance-case
*> id: currency-symbol-twice
*> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21, 2002-SR-12.2.6.2-22]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: currency-symbol-twice-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR21 (§2014:12.3.6.2 SR21 the same): "No two CURRENCY SIGN clauses within a single source unit shall specify
*> equivalent currency symbols unless they specify identical currency strings."
*> §2002:12.2.6.2 SR22: "No two occurrences of literal-8 may be the same value."
*> Both clauses give the currency symbol U, and their strings differ.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12CSTW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
    CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
