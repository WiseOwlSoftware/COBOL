*>--- conformance-case
*> id: flag_85_function_argument_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_function_argument: the same program under ALL
*> with FUNCTION-ARGUMENT OFF, so the other options are on and do not
*> flag the statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85FAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC 9.
01 R1-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MAX"
>>FLAG-85 ALL ON
>>FLAG-85 FUNCTION-ARGUMENT OFF
    COMPUTE R1 = FUNCTION MAX (FUNCTION RANDOM (3) 2) *> <<
    MOVE R1 TO R1-E
    DISPLAY R1-E
    STOP RUN.
