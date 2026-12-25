*>--- conformance-case
*> id: ord-min-zero-length-literal
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, AR-15.72.3-2,
*>    2014-AR-15.67.2-2]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The rule excludes a zero-length literal, an element that
*>    is syntactically distinguishable, and the warning mechanism
*>    indicates its violation"}
*> control: literals_with_characters_as_arguments
*> source-format: free
*>---
*> An argument of ORD-MIN is no literal of zero length (§2023:15.72.3
*> AR2, §2023:8.4.3.2.3 SR8). The control has the same program with an
*> argument that the function takes.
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
    MOVE FUNCTION ORD-MIN ("" "A") TO R MOVE R TO E *> <<
    DISPLAY "ORD-MIN            " E
    MOVE FUNCTION LENGTH (FUNCTION NATIONAL-OF ("A")) TO R MOVE R TO E
    DISPLAY "NATIONAL-OF        " E
    STOP RUN.
