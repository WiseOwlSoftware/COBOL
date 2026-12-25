*>--- conformance-case
*> id: 2002-GR-7-T2_4
*> rules: [2002-GR-7-T2.4, 2014-GR-7.1-T1.9, 2002-GR-7-p2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_acts_on_replaced_text_control
*> source-format: free
*>---
*> §2002:7, table 2: the FLAG-85 directive is processed in the
*> compilation stage, so on the text that the REPLACE statement leaves.
*> The marked statement is a de-editing MOVE statement (§2002:7.2.11.3
*> GR4 c) only when XX1 has become ED. Fails if the directive is
*> processed with the text manipulation, where XX1 names nothing.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
*> §2002:7: the actions of the two "occur in two logical stages": the
*> REPLACE statement in the first, this directive in the second.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85RT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    REPLACE ==XX1== BY ==ED==.
    MOVE 9.5 TO ED
>>FLAG-85 DE-EDITING ON
    MOVE XX1 TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
