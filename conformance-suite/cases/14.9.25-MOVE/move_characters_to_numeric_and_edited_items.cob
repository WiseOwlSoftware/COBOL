*>--- conformance-case
*> id: move_characters_to_numeric_and_edited_items
*> rules: [2002-GR-14.8.24.3-3, 2014-GR-14.9.24.3-5, GR-14.9.25.4-5, 2002-GR-14.8.24.3-4,
*>    2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.25.4 GR5 (§2014:14.9.24.3 GR5, §2002:14.8.24.3 GR3): "De-editing takes place only when the sending
*> operand is a numeric-edited data item". A is alphanumeric, so its characters " 1.50" are not de-edited; its
*> content is not numeric, and the MOVE statement sets EC-DATA-INCOMPATIBLE to exist (§2023:14.9.25.4 GR6d,
*> §2014:14.9.24.3 GR6, §2002:14.8.24.3 GR4). The same characters in the numeric-edited item E are de-edited:
*> 1.50, and nothing is raised. A compiler that de-edits by the look of the characters shows no RAISED under
*> CHARACTERS. The second rule covers a numeric or numeric-edited item as the receiving item: AB1, sent to the
*> edited item R by an alphanumeric item and by a numeric one that has it from a move to its group, sets the
*> condition too, and the digits 012 do not. R is not shown after the first two, for its content is then not
*> defined. A compiler that checks the content only for a numeric receiving item shows no RAISED there.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. MVCHARS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(5) VALUE " 1.50".
01 E PIC Z9.99.
01 N PIC 9(2)V99.
01 S PIC Z9.99.
01 G.
   05 D PIC 9(3).
01 C PIC X(3) VALUE "AB1".
01 R PIC ZZ9.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D1-P.
    DISPLAY "  RAISED"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "CHARACTERS [" A "]"
    MOVE A TO N
    MOVE 1.5 TO E
    DISPLAY "EDITED     [" E "]"
    MOVE E TO N
    MOVE N TO S
    DISPLAY "  VALUE [" S "]"
    DISPLAY "ALPHANUMERIC AB1 TO EDITED"
    MOVE C TO R
    MOVE "AB1" TO G
    DISPLAY "NUMERIC AB1 TO EDITED"
    MOVE D TO R
    MOVE "012" TO C
    DISPLAY "ALPHANUMERIC 012 TO EDITED"
    MOVE C TO R
    DISPLAY "  VALUE [" R "]"
    STOP RUN.
