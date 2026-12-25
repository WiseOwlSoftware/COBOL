*>--- conformance-case
*> id: flag_85_de_editing
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_de_editing_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 c: "A de-editing MOVE statement shall be flagged."
*> The sending operand is numeric-edited and the receiving operand
*> numeric.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85 DE-EDITING ON
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
