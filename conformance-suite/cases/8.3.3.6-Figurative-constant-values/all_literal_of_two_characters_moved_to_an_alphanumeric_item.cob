*>--- conformance-case
*> id: all_literal_of_two_characters_moved_to_an_alphanumeric_item
*> rules: [SR-8.3.3.6.3-3, 2014-SR-8.3.1.2.5.2-3, 2002-SR-8.3.1.2.5.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of all-literal-of-two-characters-moved-to-a-numeric-item: on the marked line the literal has the length 1, which
*> the rule permits with a numeric item. A literal of the length 2 may be moved to an alphanumeric item.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24ALA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4).
01 N PIC 9(4).
01 E PIC 9(4)B.
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL "12" TO A
    MOVE ALL "3" TO N  *> <<
    MOVE N TO E
    DISPLAY A " " E "."
    STOP RUN.
