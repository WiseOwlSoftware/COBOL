*>--- conformance-case
*> id: function_arguments_of_the_four_forms
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6: "Argument-1
*> shall be an identifier, a literal, a boolean expression, or an arithmetic
*> expression." Each form is written once: ABS of an item that holds -5, LENGTH
*> of a literal of 3 characters, INTEGER-OF-BOOLEAN of 1100 B-AND 0110, which is
*> 0100, and ABS of -5 * 2 - 1.
*> Fails if a form is refused, or if an expression is not evaluated.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGFORM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9 VALUE -5.
01 BO PIC 1(4) VALUE B"1100".
01 R PIC 99.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION ABS(N)
    MOVE R TO E
    DISPLAY "IDENTIFIER            " E
    COMPUTE R = FUNCTION LENGTH("ABC")
    MOVE R TO E
    DISPLAY "LITERAL               " E
    COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BO B-AND B"0110")
    MOVE R TO E
    DISPLAY "BOOLEAN EXPRESSION    " E
    COMPUTE R = FUNCTION ABS(N * 2 - 1)
    MOVE R TO E
    DISPLAY "ARITHMETIC EXPRESSION " E
    STOP RUN.
