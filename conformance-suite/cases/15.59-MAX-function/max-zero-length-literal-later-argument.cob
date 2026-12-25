*>--- conformance-case
*> id: max-zero-length-literal-later-argument
*> rules: [AR-15.59.3-3, 2014-AR-15.55.2-3]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The rule excludes a zero-length literal, an element that
*>    is syntactically distinguishable, and the warning mechanism
*>    indicates its violation"}
*> control: literals_with_characters_as_arguments
*> source-format: free
*>---
*> §2023:15.59.3 AR3 (§2014:15.55.2 AR3):
*> "Argument-1 shall not be a zero-length literal." The format of MAX
*> repeats argument-1, so the rule holds for each argument that is
*> written. The last one is of zero length. A compiler that looks at the
*> first argument alone accepts it.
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
    MOVE FUNCTION MAX ("A" "") TO E *> <<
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
