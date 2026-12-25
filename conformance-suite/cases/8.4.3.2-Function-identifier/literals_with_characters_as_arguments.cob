*>--- conformance-case
*> id: literals_with_characters_as_arguments
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, AR-15.59.3-3,
*>    2014-AR-15.55.2-3, AR-15.63.3-3, 2014-AR-15.59.2-3,
*>    AR-15.71.3-2, 2014-AR-15.66.2-2, AR-15.72.3-2,
*>    2014-AR-15.67.2-2, AR-15.66.3-3, 2014-AR-15.61.2-3]
*> accept: {from: 2014}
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
    STOP RUN.
