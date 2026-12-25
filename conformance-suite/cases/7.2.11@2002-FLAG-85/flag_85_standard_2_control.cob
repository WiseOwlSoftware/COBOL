*>--- conformance-case
*> id: flag_85_standard_2_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_standard_2: the same program under ALL with
*> STANDARD-2 OFF, so the other options are on and do not flag the
*> statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85S2C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A0 IS NATIVE
>>FLAG-85 ALL ON
>>FLAG-85 STANDARD-2 OFF
    ALPHABET A1 IS STANDARD-2 *> <<
    .
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X VALUE "X".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    STOP RUN.
