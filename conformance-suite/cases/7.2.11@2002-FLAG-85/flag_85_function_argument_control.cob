*>--- conformance-case
*> id: flag_85_function_argument_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_function_argument and
*> flag_85_all_function_argument: the function RANDOM is the argument of
*> ABS, which allows one argument only (§2002:15.6), and all the options
*> are on. The marked line draws no flag. The value of RANDOM is less
*> than one, so R1 is 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85FAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC 9.
01 R1-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ABS"
>>FLAG-85 ALL ON
    COMPUTE R1 = FUNCTION ABS (FUNCTION RANDOM (3)) *> <<
    MOVE R1 TO R1-E
    DISPLAY R1-E
    STOP RUN.
