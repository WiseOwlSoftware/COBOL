*>--- conformance-case
*> id: flag_native_arithmetic_comparison_control
*> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2, 2002-GR-7.2.12.3-3,
*>    2014-GR-7.3.13.3-3]
*> accept: [2002, 2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> The control of flag_native_arithmetic_comparison: the same program
*> with OFF for ON (§2002:7.2.12.3 GR3).
IDENTIFICATION DIVISION.
PROGRAM-ID. FLNATCMPC.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE -3.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
>>FLAG-NATIVE-ARITHMETIC OFF
    IF B = -3 DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF *> <<
    DISPLAY "END"
    STOP RUN.
