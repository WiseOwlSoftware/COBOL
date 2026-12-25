*>--- conformance-case
*> id: arguments_that_are_no_message_tags
*> rules: [SR-8.4.3.2.3-8, AR-15.59.3-1, AR-15.63.3-1, AR-15.71.3-1,
*>    AR-15.72.3-1]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> The control of max-argument-of-class-message-tag and the other tests
*> that name it: each function has an argument of the number, class,
*> category and type that its definition asks for (§2023:8.4.3.2.3 SR8).
*> The flagged tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGUMENT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 MT USAGE MESSAGE-TAG.
01 E PIC X(2).
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX (AN AN) TO E
    DISPLAY "MAX     " E
    MOVE FUNCTION MIN (AN AN) TO E
    DISPLAY "MIN     " E
    MOVE FUNCTION ORD-MAX (AN AN) TO R MOVE R TO E
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN (AN AN) TO R MOVE R TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
