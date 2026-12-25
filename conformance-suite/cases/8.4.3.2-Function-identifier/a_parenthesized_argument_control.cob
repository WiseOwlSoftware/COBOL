*>--- conformance-case
*> id: a_parenthesized_argument_control
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8:
*> "Argument-1 shall be an identifier, a literal, a boolean expression, or an
*> arithmetic expression." A is an identifier and (B) an arithmetic expression
*> in parentheses: A is no table, so (B) is no subscript of it.
*> The control of pb5781-parenthesized-argument-not-an-expression.
*> Fails if (B) is taken as a subscript of A or refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5781N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S9(4) VALUE 7.
01 B PIC S9(4) VALUE 3.
01 R PIC Z9.
PROCEDURE DIVISION.
P1.
    COMPUTE R = FUNCTION MIN (A (B))
    DISPLAY R
    STOP RUN.
