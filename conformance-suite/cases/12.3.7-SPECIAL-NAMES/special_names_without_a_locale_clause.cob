*>--- conformance-case
*> id: special_names_without_a_locale_clause
*> rules: [SR-12.3.7.3-18, 2014-SR-12.3.6.2-18]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:12.3.6.2 SR18: "Literal-7 shall be an alphanumeric or national literal that is not a figurative constant": an
*> alphanumeric one here, "$". The control of the four tests locale_clause_boolean_literal, locale_clause_numeric_literal,
*> order_table_clause_boolean_literal and order_table_clause_numeric_literal, which add one clause to it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SR10X.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "$"
    .
PROCEDURE DIVISION.
M1.
    DISPLAY "CONTROL"
    STOP RUN.
