*>--- conformance-case
*> id: pb8224-condition-as-argument-after-subscript
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8224. A subscripted identifier and a relational operator in an argument list. An argument is "an identifier, a
*> literal, a boolean expression, or an arithmetic expression" (§2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8; §2002:8.4.2.2.2 SR6),
*> not a condition, and the parentheses are balanced. The right parenthesis of the subscript does not end the argument list, so
*> the message is the one that FUNCTION MAX(N = 2) has. The control is pb8224_balanced_parentheses.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 T.
   02 E PIC 9 OCCURS 3 TIMES.
01 N PIC 9(4)V99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = FUNCTION MAX(E(1) = 2)
    STOP RUN.
