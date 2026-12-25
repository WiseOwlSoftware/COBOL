*>--- conformance-case
*> id: flag_85_de_editing_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_de_editing: the same program under ALL with
*> DE-EDITING OFF, so the other options are on and do not flag the
*> statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85 ALL ON
>>FLAG-85 DE-EDITING OFF
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
