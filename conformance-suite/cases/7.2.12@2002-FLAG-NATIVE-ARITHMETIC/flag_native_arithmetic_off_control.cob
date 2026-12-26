*>--- conformance-case
*> id: flag_native_arithmetic_off_control
*> rules: [2002-GR-7.2.12.3-3, 2014-GR-7.3.13.3-3, 2002-FMT-7.2.12.1,
*>    2014-FMT-7.3.13.1, 2002-GR-7.2.12.3-2]
*> accept: [2002, 2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR3: "If OFF is specified, no flagging for native
*> arithmetic shall occur." The control of
*> pb5600-flag-native-arithmetic-onoff: the same program with OFF after
*> ON. That test fails when the marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5600FNC.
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
>>FLAG-NATIVE-ARITHMETIC ON
>>FLAG-NATIVE-ARITHMETIC OFF
    ADD B TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
