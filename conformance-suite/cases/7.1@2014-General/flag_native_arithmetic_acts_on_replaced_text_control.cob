*>--- conformance-case
*> id: flag_native_arithmetic_acts_on_replaced_text_control
*> rules: [2014-GR-7.1-T1.10]
*> accept: [2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> The control of 2014-GR-7_1-T1_10-flag-native-stage: the same program
*> with OFF for ON (§2014:7.3.13.3 GR3).
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGST10C.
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
>>FLAG-NATIVE-ARITHMETIC OFF
    ADD XX1 TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
