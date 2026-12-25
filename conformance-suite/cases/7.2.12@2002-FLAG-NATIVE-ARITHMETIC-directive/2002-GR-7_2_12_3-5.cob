*>--- conformance-case
*> id: 2002-GR-7_2_12_3-5
*> rules: [2002-GR-7.2.12.3-5, 2014-GR-7.3.13.3-5, 2002-GR-7.2.12.3-2,
*>    2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR5: "If the FLAG-NATIVE-ARITHMETIC directive is not
*> specified, the default is off." The control of
*> flag_native_arithmetic_on: the same program without the directive.
*> That test fails when the marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLAGNAT5.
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
    ADD B TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
