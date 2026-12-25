*>--- conformance-case
*> id: pb5781-parenthesized-argument-not-an-expression
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: a_parenthesized_argument_control
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8:
*> "Argument-1 shall be an identifier, a literal, a boolean expression, or an
*> arithmetic expression." A is no table, so the parenthesis after it begins
*> the next argument. (B A) is two operands without an operator between them:
*> none of the four.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5781N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S9(4) VALUE 7.
01 B PIC S9(4) VALUE 3.
01 R PIC Z9.
PROCEDURE DIVISION.
P1.
    COMPUTE R = FUNCTION MIN (A (B A)) *> <<
    DISPLAY R
    STOP RUN.
