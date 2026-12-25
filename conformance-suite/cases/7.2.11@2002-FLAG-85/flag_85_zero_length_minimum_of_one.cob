*>--- conformance-case
*> id: flag_85_zero_length_minimum_of_one
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_zero_length_display, with the same
*> directive. The table of VG has one to five occurrences, so VG
*> cannot be a zero-length item, and the marked line draws no
*> flag (§2002:7.2.11.3 GR4k).
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85ZDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 TB PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABC" TO VG
>>FLAG-85 ZERO-LENGTH ON
    DISPLAY "[" VG "]" *> <<
    STOP RUN.
