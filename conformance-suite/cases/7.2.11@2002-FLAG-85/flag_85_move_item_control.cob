*>--- conformance-case
*> id: flag_85_move_item_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_move_item: the same program under ALL with
*> MOVE OFF, so the other options are on and do not flag the statement
*> either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85MIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X32 PIC X(32) VALUE "00000000000000000000000000000045".
01 N2 PIC 99.
01 N2-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MOVE"
>>FLAG-85 ALL ON
>>FLAG-85 MOVE OFF
    MOVE X32 TO N2 *> <<
    MOVE N2 TO N2-E
    DISPLAY N2-E
    STOP RUN.
