*>--- conformance-case
*> id: literals_with_characters_as_arguments
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8]
*> accept: {from: 2014}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> The control of max-zero-length-literal and the other tests that name
*> it: each function has an argument of the number, class, category and
*> type that its definition asks for (§2023:8.4.3.2.3 SR8). The flagged
*> tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITERALS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3).
01 C3 PIC N(3).
01 E PIC X(3).
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX ("A" "A") TO E
    DISPLAY "MAX                " E
    MOVE FUNCTION MIN ("A" "A") TO E
    DISPLAY "MIN                " E
    MOVE FUNCTION ORD-MAX ("A" "A") TO R MOVE R TO E
    DISPLAY "ORD-MAX            " E
    MOVE FUNCTION ORD-MIN ("A" "A") TO R MOVE R TO E
    DISPLAY "ORD-MIN            " E
    MOVE FUNCTION LENGTH (FUNCTION NATIONAL-OF ("A")) TO R MOVE R TO E
    DISPLAY "NATIONAL-OF        " E
    MOVE FUNCTION STANDARD-COMPARE ("A" "A") TO E
    DISPLAY "STANDARD-COMPARE 1 " E
    MOVE FUNCTION STANDARD-COMPARE ("A" "A") TO E
    DISPLAY "STANDARD-COMPARE 2 " E
    STOP RUN.
