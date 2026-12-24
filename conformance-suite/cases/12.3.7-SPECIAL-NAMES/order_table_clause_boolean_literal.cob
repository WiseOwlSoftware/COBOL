*>--- conformance-case
*> id: order_table_clause_boolean_literal
*> rules: [SR-12.3.7.3-10, 2014-SR-12.3.6.2-10, 2002-SR-12.2.6.2-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: special_names_without_a_locale_clause
*> requires: [A.3-25]
*> source-format: free
*>---
*> §2014:12.3.6.2 SR10: "Literal-4 and literal-9 shall be alphanumeric or national literals." Literal-9, of the ORDER TABLE clause, is
*> a boolean literal here. The class is wrong whatever content the implementor allows for the literal (§2014:12.3.6.3 GR17).
*> The legal form is not portable for that reason: no content is one that every implementation allows.
IDENTIFICATION DIVISION.
PROGRAM-ID. SR10X.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "$"
    ORDER TABLE OT1 IS B"1" *> <<
    .
PROCEDURE DIVISION.
M1.
    DISPLAY "CONTROL"
    STOP RUN.
