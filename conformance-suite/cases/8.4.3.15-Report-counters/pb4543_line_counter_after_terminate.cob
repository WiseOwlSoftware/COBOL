*>--- conformance-case
*> id: pb4543_line_counter_after_terminate
*> rules: [GR-13.18.57.4-6, GR-8.4.3.15.4-4, 2014-GR-13.18.57.3-6, 2014-GR-8.4.2.15.3-4]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4543, PB4613. Fails on the fault that record is of: Report Writer: LINE-COUNTER is 1 after TERMINATE prints the
*> page footing.
*> §2023:13.18.57.4 rule 6 f) (2014 and 2023): "The page footing, if defined, is printed as the last report group on each
*> page of the current report", so TERMINATE prints it on line 13. §2023:8.4.3.15.4 rule 4: "The value of LINE-COUNTER after
*> the printing of a report group is the same as the line number of the last line printed". §2023:8.4.3.15.4 rule 3 resets
*> LINE-COUNTER to zero only "whenever a page advance takes place", and none takes place after the last page footing: a page
*> advance is the sequence §2023:14.9.16.4 rule 6 gives for a GENERATE whose page fit fails (page footing, advance to the
*> next physical page, "LINE-COUNTER is set to zero.", page heading), and no GENERATE follows the TERMINATE. Even if one were
*> assumed, LINE-COUNTER would be 0, never 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4543FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT F-RPT ASSIGN TO "lc.out".
DATA DIVISION.
FILE SECTION.
FD F-RPT REPORT IS R-ONE.
WORKING-STORAGE SECTION.
01 WS-AMT PIC 999 VALUE 7.
REPORT SECTION.
RD R-ONE
PAGE LIMIT IS 14 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 R-DET TYPE DETAIL LINE PLUS 1.
05 COLUMN 1 PIC 999 SOURCE WS-AMT.
01 R-PF TYPE PAGE FOOTING LINE 13.
05 COLUMN 1 PIC X(8) VALUE "PAGE FTR".
PROCEDURE DIVISION.
MAIN-PARA.
OPEN OUTPUT F-RPT
INITIATE R-ONE
GENERATE R-DET
DISPLAY "AFTER GENERATE LINE " LINE-COUNTER
TERMINATE R-ONE
DISPLAY "AFTER TERMINATE LINE " LINE-COUNTER
CLOSE F-RPT
STOP RUN.
