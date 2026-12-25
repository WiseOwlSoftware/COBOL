*>--- conformance-case
*> id: ord-max-argument-of-class-message-tag
*> rules: [SR-8.4.3.2.3-8, AR-15.71.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: arguments_that_are_no_message_tags
*> requires: [A.3-4]
*> source-format: free
*>---
*> Argument-1 of ORD-MAX is not of class message-tag; MT is
*> (§2023:15.71.3 AR1, §2023:8.4.3.2.3 SR8). The control has the same
*> program with an argument that the function takes.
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
    MOVE FUNCTION ORD-MAX (MT MT) TO R MOVE R TO E *> <<
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN (AN AN) TO R MOVE R TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
