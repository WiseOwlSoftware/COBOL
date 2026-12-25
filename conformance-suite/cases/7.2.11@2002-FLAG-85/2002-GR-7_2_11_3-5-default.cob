*>--- conformance-case
*> id: 2002-GR-7_2_11_3-5-default
*> rules: [2002-GR-7.2.11.3-5, 2014-GR-7.3.12.3-5,
*>    2002-GR-7.2.11.3-1, 2014-GR-7.3.12.3-1, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_default_is_off_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR5: "If the FLAG-85 directive is not specified, the
*> default for all options is off." With the directive the de-editing
*> MOVE statement is flagged (GR4 c); the control has no directive and
*> draws nothing.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F855.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 8.5 TO ED
>>FLAG-85 ALL ON
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
