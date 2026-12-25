*>--- conformance-case
*> id: flag_85_set_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_set and flag_85_all_set: the group item has a
*> fixed length, and all the options are on. The marked line draws no
*> flag.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85SEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   88 VG-OK VALUE "AAA".
   05 TB PIC X OCCURS 3.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "BBB" TO VG
    DISPLAY VG
>>FLAG-85 ALL ON
    SET VG-OK TO TRUE *> <<
    DISPLAY VG
    STOP RUN.
