*>--- conformance-case
*> id: flag_14_value_editing_alphanumeric_literal_control
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 j: "VALUE-EDITING. A VALUE clause for a numeric-edited data item that does not contain any editing
*> symbols and is specified as a literal shall be flagged."
*> The same item, without the directive.
*> The control of flag_14_value_editing_alphanumeric_literal, which fails when the
*> marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14VEAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC ZZ9 VALUE "123". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY E
    STOP RUN.
