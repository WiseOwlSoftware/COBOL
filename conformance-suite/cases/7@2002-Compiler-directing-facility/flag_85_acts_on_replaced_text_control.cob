*>--- conformance-case
*> id: flag_85_acts_on_replaced_text_control
*> rules: [2002-GR-7-T2.4, 2014-GR-7.1-T1.9]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of 2002-GR-7-T2_4: the same program with DE-EDITING OFF.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85RTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    REPLACE ==XX1== BY ==ED==.
    MOVE 9.5 TO ED
>>FLAG-85 ALL ON
>>FLAG-85 DE-EDITING OFF
    MOVE XX1 TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
