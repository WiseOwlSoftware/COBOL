*>--- conformance-case
*> id: flag_85_move_item_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_move_item: the receiving item is alphanumeric,
*> not numeric, and all the options are on. The marked line draws no
*> flag.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85MIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X32 PIC X(32) VALUE "00000000000000000000000000000045".
01 Y32 PIC X(32).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MOVE"
>>FLAG-85 ALL ON
    MOVE X32 TO Y32 *> <<
    DISPLAY Y32(31:2)
    STOP RUN.
