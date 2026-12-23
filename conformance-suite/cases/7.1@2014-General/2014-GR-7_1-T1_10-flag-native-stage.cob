*>--- conformance-case
*> id: 2014-GR-7_1-T1_10-flag-native-stage
*> rules: [2014-GR-7.1-T1.10, 2014-GR-7.1-p2]
*> accept: [2014]
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> Table 1 row 10 (§2014:7.1) gives FLAG-NATIVE-ARITHMETIC the compilation stage. The statement below exists only after REPLACE, a
*> text manipulation directive, has been processed, so it is flagged only if the directive acts on the text that stage produces.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "ON  7".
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
    REPLACE ==XX1== BY ==ADD B TO R==.
>>FLAG-NATIVE-ARITHMETIC ON
    XX1
    MOVE R TO R-E
    DISPLAY "ON " R-E
    STOP RUN.
