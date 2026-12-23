*>--- conformance-case
*> id: pb7999-parenthesis-that-is-no-expression
*> rules: [SR-8.4.3.2.3-8, SR-8.4.2.3.3-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a boolean expression, or an arithmetic expression". A is no
*> table element, so (B A) begins an argument, and two items in one parenthesis are no expression.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7999NE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9 VALUE 4.
01 B PIC S9 VALUE 3.
01 X PIC 99.
PROCEDURE DIVISION.
    COMPUTE X = FUNCTION SUM (A (B A)).
    STOP RUN.
