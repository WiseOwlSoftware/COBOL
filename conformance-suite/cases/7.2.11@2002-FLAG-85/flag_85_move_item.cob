*>--- conformance-case
*> id: flag_85_move_item
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_move_item_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 f: "If an alphanumeric literal or data item is
*> moved to a numeric data item and the number of characters in the
*> sending operand is greater than 31, the MOVE statement shall be
*> flagged." The data item has 32 characters.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85MI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X32 PIC X(32) VALUE "00000000000000000000000000000045".
01 N2 PIC 99.
01 N2-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MOVE"
>>FLAG-85 MOVE ON
    MOVE X32 TO N2 *> <<
    MOVE N2 TO N2-E
    DISPLAY N2-E
    STOP RUN.
