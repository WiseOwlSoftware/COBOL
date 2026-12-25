*>--- conformance-case
*> id: flag_85_off_alone
*> rules: [2002-FMT-7.2.11.1, 2014-FMT-7.3.12.1,
*>    2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2, 2002-GR-7.2.11.3-3,
*>    2014-GR-7.3.12.3-3]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_no_word: the same program with a second
*> directive that has the word OFF alone, so OFF is for ALL
*> (§2002:7.2.11.1) and "flagging for the selected option or
*> options is disabled" (§2002:7.2.11.3 GR3).
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85NWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7.5 TO ED
>>FLAG-85
>>FLAG-85 OFF
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
