*>--- conformance-case
*> id: flag_85_function_argument_random_alone
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_function_argument_second, with the same
*> directive. No arithmetic expression in parentheses follows
*> RANDOM, so the marked line draws no flag (§2002:7.2.11.3
*> GR4e). RANDOM is below one, so the greatest argument is 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85FSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC 9.
01 R1-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MAX"
>>FLAG-85 FUNCTION-ARGUMENT ON
    COMPUTE R1 = FUNCTION MAX (2 FUNCTION RANDOM) *> <<
    MOVE R1 TO R1-E
    DISPLAY R1-E
    STOP RUN.
