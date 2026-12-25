*>--- conformance-case
*> id: 2002-GR-7_2_12_3-4
*> rules: [2002-GR-7.2.12.3-4, 2014-GR-7.3.13.3-4, 2002-GR-7.2.12.3-2,
*>    2014-GR-7.3.13.3-2, 2002-GR-7.2.12.3-1]
*> accept: [2002, 2014]
*> requires: [A.3-16]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR4: "If native arithmetic is in effect, no flagging
*> of native arithmetic occurs." The control of
*> 2002-GR-7_2_12_3-2-implied-on: the same program with ARITHMETIC IS
*> NATIVE. That test fails when the marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLAGNAT4.
OPTIONS.
    ARITHMETIC IS NATIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
>>FLAG-NATIVE-ARITHMETIC
    ADD B TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
