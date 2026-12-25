*>--- conformance-case
*> id: flag_85_numval_c_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_numval_c: the same program under ALL with
*> NUMVAL OFF, so the other options are on and do not flag the statement
*> either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85NVCC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "NUMVAL-C"
>>FLAG-85 ALL ON
>>FLAG-85 NUMVAL OFF
    COMPUTE NV = FUNCTION NUMVAL-C ("34") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
