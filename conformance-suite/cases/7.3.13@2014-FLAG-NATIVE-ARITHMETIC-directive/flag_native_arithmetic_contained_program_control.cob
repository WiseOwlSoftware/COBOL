*>--- conformance-case
*> id: flag_native_arithmetic_contained_program_control
*> rules: [2014-GR-7.3.13.3-1, 2002-GR-7.2.12.3-1]
*> accept: [2002, 2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> The control of suite14_flag_native_arithmetic_contained_program: the
*> same programs with OFF for ON (§2014:7.3.13.3 GR3).
IDENTIFICATION DIVISION.
PROGRAM-ID. W4S264C.
OPTIONS.
    ARITHMETIC IS STANDARD.
PROCEDURE DIVISION.
MAIN-P.
    CALL "W4S264C2"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. W4S264C2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 1.
01 RE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CONTAINED"
>>FLAG-NATIVE-ARITHMETIC OFF
    ADD B TO R *> <<
    MOVE R TO RE
    DISPLAY RE.
END PROGRAM W4S264C2.
END PROGRAM W4S264C.
