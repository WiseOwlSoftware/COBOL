*>--- conformance-case
*> id: flag_85_de_editing_edited_receiver
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_de_editing_alphanumeric_receiver
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4c: "A de-editing MOVE statement shall be
*> flagged." The sending item is numeric-edited and the receiving
*> item too, so de-editing takes place (§2002:14.8.24.3 GR3).
*> The marked line is flagged and the program gives its result
*> all the same. Fails if the compiler reports no diagnostic at
*> the marked line that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 E2 PIC ZZ9.99.
01 X6 PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85 DE-EDITING ON
    MOVE ED TO E2 *> <<
    DISPLAY "[" E2 "]"
    STOP RUN.
