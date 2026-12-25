*>--- conformance-case
*> id: flag_85_zero_length_display
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_zero_length_minimum_of_one
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4k: "any statement that references a data
*> item that could be a zero-length item shall be flagged." VG
*> has a table with zero to five occurrences and no other item
*> (§2002:8.5.4 rule 1); it has three when the statement is
*> executed.
*> The marked line is flagged and the program gives its result
*> all the same. Fails if the compiler reports no diagnostic at
*> the marked line that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85ZD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 TB PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABC" TO VG
>>FLAG-85 ZERO-LENGTH ON
    DISPLAY "[" VG "]" *> <<
    STOP RUN.
