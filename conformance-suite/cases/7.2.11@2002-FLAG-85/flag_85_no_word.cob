*>--- conformance-case
*> id: flag_85_no_word
*> rules: [2002-FMT-7.2.11.1, 2014-FMT-7.3.12.1,
*>    2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2, 2002-GR-7.2.11.3-3,
*>    2014-GR-7.3.12.3-3]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_off_alone
*> source-format: free
*>---
*> §2002:7.2.11.1: ALL and ON are not underlined, so each may be
*> left out, and each is the default of its braces
*> (§2002:5.1.5.2). The directive without a word is the directive
*> with ALL and ON: a de-editing MOVE statement is flagged
*> (§2002:7.2.11.3 GR2, GR4a and GR4c).
*> The marked line is flagged and the program gives its result
*> all the same. Fails if the compiler reports no diagnostic at
*> the marked line that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85NW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
