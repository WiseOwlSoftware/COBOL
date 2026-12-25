*>--- conformance-case
*> id: flag_85_numval_control
*> rules: [2002-GR-7.2.11.3-1, 2014-GR-7.3.12.3-1, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4, 2014-DOC-A.1-73]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of 2002-GR-7_2_11_3-1-numval: the same program under ALL
*> with NUMVAL OFF, so the other options are on and do not flag the
*> statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F851C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "NUMVAL"
>>FLAG-85 ALL ON
>>FLAG-85 NUMVAL OFF
    COMPUTE NV = FUNCTION NUMVAL ("12") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
