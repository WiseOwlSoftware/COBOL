*>--- conformance-case
*> id: flag_85_set
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_set_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 h: "If a condition-setting format SET statement
*> references a variable length group item, the SET statement shall be
*> flagged." The conditional variable VG has a table with one to five
*> occurrences, so it is no item that ZERO-LENGTH flags.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85SE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   88 VG-OK VALUE "AAA".
   05 TB PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "BBB" TO VG
    DISPLAY VG
>>FLAG-85 SET ON
    SET VG-OK TO TRUE *> <<
    DISPLAY VG
    STOP RUN.
