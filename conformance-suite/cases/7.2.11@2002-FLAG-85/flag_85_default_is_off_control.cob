*>--- conformance-case
*> id: flag_85_default_is_off_control
*> rules: [2002-GR-7.2.11.3-5, 2014-GR-7.3.12.3-5, 2002-GR-7.2.11.3-1,
*>    2014-GR-7.3.12.3-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of 2002-GR-7_2_11_3-5-default: the same program without
*> the directive.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F855C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 8.5 TO ED
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
