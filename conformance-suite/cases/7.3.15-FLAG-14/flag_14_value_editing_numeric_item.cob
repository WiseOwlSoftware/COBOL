*>--- conformance-case
*> id: flag_14_value_editing_numeric_item
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 j: "VALUE-EDITING. A VALUE clause for a numeric-edited data item that does not contain any editing
*> symbols and is specified as a literal shall be flagged."
*> The item is numeric, not numeric-edited, and the literal is the same.
*> The control of flag_14_value_editing_numeric_edited_item, which fails when the
*> marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14VENC.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>FLAG-14 VALUE-EDITING ON
01 E PIC 999 VALUE 7. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "END"
    STOP RUN.
