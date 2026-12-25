*>--- conformance-case
*> id: picture_editing_for_literals_of_two_widths_flagged
*> rules: [SR-13.18.40.3-12]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb528_picture_editing_transparency_2023
*> source-format: free
*>---
*> §2023:13.18.40.3 SR12 a): "Literal-2 and literal-3 shall occupy the same
*> number of character positions."
*> Literal-2 has two positions and literal-3 has one. The control has the
*> FOR phrase with one literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. PEWID2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  FA PIC 99L EDITING L FOR NEGATIVE IS "CR" POSITIVE IS "+". *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE -5 TO FA
    DISPLAY "[" FA "]"
    STOP RUN.
