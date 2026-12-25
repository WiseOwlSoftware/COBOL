*>--- conformance-case
*> id: flag_85_zero_length_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_zero_length: the same program under ALL with
*> ZERO-LENGTH OFF, so the other options are on and do not flag the
*> statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85ZLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 TB PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
01 X5 PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABC" TO VG
>>FLAG-85 ALL ON
>>FLAG-85 ZERO-LENGTH OFF
    MOVE VG TO X5 *> <<
    DISPLAY "[" X5 "]"
    STOP RUN.
