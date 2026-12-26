*>--- conformance-case
*> id: flag_14_value_editing_alphanumeric_literal
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: flag_14_value_editing_alphanumeric_literal_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 j: "VALUE-EDITING. A VALUE clause for a numeric-edited data item that does not contain any editing
*> symbols and is specified as a literal shall be flagged."
*> The literal is alphanumeric and has three digits and no editing symbol. The control has no directive.
*> Fails if the marked line is not flagged: a compiler that looks at numeric literals only.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14VEA.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>FLAG-14 VALUE-EDITING ON
01 E PIC ZZ9 VALUE "123". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY E
    STOP RUN.
