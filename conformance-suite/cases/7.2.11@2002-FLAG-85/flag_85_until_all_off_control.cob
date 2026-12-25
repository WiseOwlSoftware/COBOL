*>--- conformance-case
*> id: flag_85_until_all_off_control
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of 2002-GR-7_2_11_3-2-follows: the same programs, where
*> the second directive turns off all options.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F852C.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "FIRST"
>>FLAG-85 NUMVAL
>>FLAG-85 ALL OFF
    CALL "W6F852C2"
    STOP RUN.
END PROGRAM W6F852C.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F852C2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE NV = FUNCTION NUMVAL ("12") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    GOBACK.
END PROGRAM W6F852C2.
