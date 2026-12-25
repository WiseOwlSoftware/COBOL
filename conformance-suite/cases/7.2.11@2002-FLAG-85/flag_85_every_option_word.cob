*>--- conformance-case
*> id: flag_85_every_option_word
*> rules: [2002-FMT-7.2.11.1, 2014-FMT-7.3.12.1, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_every_option_word_control
*> source-format: free
*>---
*> §2002:7.2.11.1: the general format, with every option word in one
*> directive and the optional word ON omitted. GR4 c flags the
*> de-editing MOVE statement.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85EW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 6.5 TO ED
>>FLAG-85 CORRESPONDING DE-EDITING DIVIDE FUNCTION-ARGUMENT MOVE NUMVAL SET STANDARD-1 STANDARD-2 ZERO-LENGTH
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
