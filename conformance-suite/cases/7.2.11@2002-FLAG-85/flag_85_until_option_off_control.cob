*>--- conformance-case
*> id: flag_85_until_option_off_control
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_until_option_off: the same program, where
*> NUMVAL is the option turned off.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85UOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OFF"
>>FLAG-85 NUMVAL DIVIDE ON
>>FLAG-85 NUMVAL OFF
    COMPUTE NV = FUNCTION NUMVAL ("56") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
