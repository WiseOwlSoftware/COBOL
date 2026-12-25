*>--- conformance-case
*> id: flag_85_move_literal_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_move_literal: the same program with a literal
*> of 31 characters, and the directive is the same.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85MLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N2 PIC 99.
01 N2-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MOVE"
>>FLAG-85 ALL
    MOVE "0000000000000000000000000000046" TO N2 *> <<
    MOVE N2 TO N2-E
    DISPLAY N2-E
    STOP RUN.
