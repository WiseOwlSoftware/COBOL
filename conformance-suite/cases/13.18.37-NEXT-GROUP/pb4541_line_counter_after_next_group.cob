*>--- conformance-case
*> id: pb4541_line_counter_after_next_group
*> rules: [GR-13.18.37.4-2, GR-13.18.37.4-4, GR-8.4.3.15.4-4, 2014-GR-13.18.37.3-2, 2014-GR-13.18.37.3-4,
*>    2014-GR-8.4.2.15.3-4]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4541, PB4613. Fails on the fault that record is of: Report Writer: LINE-COUNTER after GENERATE does not include
*> the group's NEXT GROUP adjustment.
*> §2023:13.18.37.4 2): "The NEXT GROUP clause modifies the value of the current report's LINE-COUNTER after the printing of
*> the last line, if any, of the report group in whose description the clause appears." §2023:13.18.37.4 4) b): for a body
*> group, "If the NEXT GROUP clause is relative and if the sum of integer-2 and LINE-COUNTER is less than the FOOTING
*> integer, integer-2 is added to LINE-COUNTER". §2023:13.18.37.4 4) a): if the clause is absolute and "LINE-COUNTER is less
*> than integer-1", "LINE-COUNTER is set equal to integer-1". The report-counter rule says the same from the register's side,
*> §2023:8.4.3.15.4 4): "The value of LINE-COUNTER after the printing of a report group is the same as the line number of the
*> last line printed, unless a NEXT GROUP clause is defined for the report group, in which case the final value of
*> LINE-COUNTER is defined by the general rules for the NEXT GROUP clause." D1 prints on line 5, then LINE-COUNTER becomes 5
*> + 2 = 7; D2 prints on line 8, then LINE-COUNTER becomes 12. The NEXT GROUP clause and these rules are in the 2002 and 2014
*> editions (the Report Writer returned to the standard in 2002).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4541FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "nxtgrp.out".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 V PIC 9 VALUE 1.
REPORT SECTION.
RD RPT
    PAGE LIMIT 20 LINES
    HEADING 1
    FIRST DETAIL 3
    LAST DETAIL 16
    FOOTING 18.
01 D1 TYPE DETAIL LINE 5 NEXT GROUP PLUS 2.
   05 COLUMN 1 PIC 9 SOURCE V.
01 D2 TYPE DETAIL LINE PLUS 1 NEXT GROUP 12.
   05 COLUMN 1 PIC 9 SOURCE V.
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    GENERATE D1
    DISPLAY "AFTER D1 LC " LINE-COUNTER
    GENERATE D2
    DISPLAY "AFTER D2 LC " LINE-COUNTER
    TERMINATE RPT
    CLOSE RPT-FILE
    STOP RUN.
