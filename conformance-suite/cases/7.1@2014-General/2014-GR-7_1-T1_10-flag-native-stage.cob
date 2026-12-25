*>--- conformance-case
*> id: 2014-GR-7_1-T1_10-flag-native-stage
*> rules: [2014-GR-7.1-T1.10, 2014-GR-7.1-p2]
*> accept: [2014]
*> flag: {kind: directive, at: [2014]}
*> control: flag_native_arithmetic_acts_on_replaced_text_control
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2014:7.1, table 1: the FLAG-NATIVE-ARITHMETIC directive is processed
*> in the compilation stage, so on the text that the REPLACE statement
*> leaves. The marked statement has an operand of usage binary-long, for
*> which native arithmetic is used (§2014:8.8.1.3), only when XX1 has
*> become B.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGST10.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
    REPLACE ==XX1== BY ==B==.
    DISPLAY "REPLACED"
>>FLAG-NATIVE-ARITHMETIC ON
    ADD XX1 TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
