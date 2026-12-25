*>--- conformance-case
*> id: flag_85_every_option_word_control
*> rules: [2002-FMT-7.2.11.1, 2014-FMT-7.3.12.1, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_every_option_word: the same program with ALL
*> ON and then every option word OFF.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85EWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC Z9.9.
01 NUM PIC 99V9.
01 NUM-E PIC Z9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 6.5 TO ED
>>FLAG-85 ALL ON
>>FLAG-85 CORRESPONDING DE-EDITING DIVIDE FUNCTION-ARGUMENT MOVE NUMVAL SET STANDARD-1 STANDARD-2 ZERO-LENGTH OFF
    MOVE ED TO NUM *> <<
    MOVE NUM TO NUM-E
    DISPLAY NUM-E
    STOP RUN.
