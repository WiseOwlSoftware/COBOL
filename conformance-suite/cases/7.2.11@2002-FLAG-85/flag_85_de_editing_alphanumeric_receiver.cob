*>--- conformance-case
*> id: flag_85_de_editing_alphanumeric_receiver
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_de_editing_edited_receiver, with the
*> same directive. The receiving item is alphanumeric, and
*> "De-editing takes place only when the sending operand is a
*> numeric-edited data item and the receiving item is a numeric
*> or a numeric-edited data item" (§2002:14.8.24.3 GR3). So the
*> marked line draws no flag.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DRC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 E2 PIC ZZ9.99.
01 X6 PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85 DE-EDITING ON
    MOVE ED TO X6 *> <<
    DISPLAY "[" X6 "]"
    STOP RUN.
