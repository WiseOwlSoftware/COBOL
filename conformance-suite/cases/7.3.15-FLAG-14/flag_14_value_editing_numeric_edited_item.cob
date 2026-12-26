*>--- conformance-case
*> id: flag_14_value_editing_numeric_edited_item
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: flag_14_value_editing_numeric_item
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 j: "VALUE-EDITING. A VALUE clause for a numeric-edited data item that does not contain any editing
*> symbols and is specified as a literal shall be flagged."
*> The item is numeric-edited. In the control, it is numeric.
*> Fails if the marked line is not flagged, or if the one of the control is flagged too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14VEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>FLAG-14 VALUE-EDITING ON
01 E PIC ZZ9 VALUE 7. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "END"
    STOP RUN.
